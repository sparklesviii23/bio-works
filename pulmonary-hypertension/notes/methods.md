# Technical notes and derivations

The question numbers refer to the 40-item atlas. Each derivation is conditional on the observation model stated here. The numerical examples illustrate mathematical possibilities. None of the unitless states has been calibrated for bedside use. Equations are in plain text to make the file portable.

## What counts as evidence

- **Proved under assumptions** means an algebraic result or a constructive, independently checked bound within a specified model. An inverse can be unique in one model and fail after adding a single unmeasured variable.
- **Counterexample** refutes an unrestricted statement. Its existence does not establish how common the exception is.
- **Reproduced** means a result could be recovered from supplied data or archived fitted outputs. A replay of stored predictions verifies less than independent training.
- **Empirical estimate** includes reanalysis of public data, literature observations and numerical experiments. Each item names the source and population or states that it is simulated.
- **Unresolved** identifies the missing comparison or observation. Every numbered topic retains a biological, clinical or external validation question.

The original seven-gene panel is YAP1, WWTR1, LOX, LOXL2, COL1A1, CCN2 (CTGF) and CCN1 (CYR61). A score is the unweighted mean of gene-wise z scores with sample standard deviations across a designated comparison set. This is a relative scale. A difference of one is not one standard deviation of the composite. If the population used for scaling changes, the relative weights change too. Raw score differences should not be pooled across these contexts.

## 1–3 · Conservation and binding scores

### A convex formulation for competitive binding

Consider positive free concentrations f, conserved totals T>0, nonnegative stoichiometric rows sⱼ and positive association factors Kⱼ. Define y=log f componentwise and complex concentrations bⱼ=Kⱼ exp(sⱼ·y). With monomeric free species explicitly included, minimize

    V(y) = Σᵢ exp(yᵢ) + Σⱼ Kⱼ exp(sⱼ·y) − T·y
    gradient = f + Sᵀ b − T
    Hessian J = diag(f) + Sᵀ diag(b) S.

For any nonzero vector v, vᵀJv = Σ fᵢvᵢ² + Σ bⱼ(sⱼ·v)² > 0. Each exp(yᵢ)−Tᵢyᵢ has a finite minimum and diverges at both extremes. The remaining terms are nonnegative. Hence V is coercive and strictly convex, giving exactly one equilibrium. Differentiating with respect to a log total gives d log b/d log Tₖ = S J⁻¹ eₖ Tₖ. This expression can have either sign for a receptor complex.

The executable example in `src/molecular.py` has two ligands, one receptor and one soluble sink, with totals (1,4,1,t) and four dissociation parameters (0.3,0.1,k,0.03). These are abstract channels. It omits synthesis, multiscale trafficking, gradients, cooperative intracellular feedback, effective potency and cell injury. Adding species does not fix missing total and affinity data. Positive mass balance alone also says nothing about whether a particular downstream channel is beneficial.

### A finite ranking test

For the five natural-ligand pairs with two reported coordinate-copy scores, apparent standard binding energy is RT ln(Kd/1 M) at an illustrative 298.15 K. The minimax residual after adding an arbitrary common offset equals half the range of score minus apparent energy. This follows by centering the largest and smallest residual and applying the triangle inequality. Apparent SPR affinities can include multivalency and platform effects.

For copy weight w between zero and one, pairwise score differences are affine. Each pair can cross at most once unless identical. Partition [0,1] at every crossing and evaluate the open intervals. The comparisons in `binding_intervals.csv` and `binding_robustness.csv` concern untied rankings. We separately enumerate the full 5! rank null and 90 combinations of literature measurements. The latter are scenarios, not 90 independent experiments. A reporter assay has a different endpoint and is checked separately. No new molecular constructs or unvalidated human activity predictions are inferred.

### A shape theorem for a single competitive receptor pool

This argument tests a more restrictive model than the convex equilibrium above. Let x and y denote nonnegative binding weights of two agonists and let

    s(x,y) = (s₀ + ax + by)/(1+x+y),    a,b ≥ s₀.

The measured output is any nondecreasing function of s. Follow the edge from (X,0) to (X,Y) to (0,Y), monotonically along each leg, with positive X,Y. Each leg is monotone because its derivative has constant sign. A decline on the first leg would require b < (s₀+aX)/(1+X) ≤ a. An increase on the second leg would require a < (s₀+bY)/(1+Y) ≤ b. The two conditions conflict. Thus every interior response is at least the smaller of any flanking pair. The possible peaks are at either endpoint or the corner, allowing flat stretches. The proof allows unequal affinities and unknown monotone reporter calibration. It requires agonist efficacies no lower than background, a fixed receptor context and the stipulated path in free binding weights. Nominal concentrations need not follow that path under depletion, feedback, time dependence or sequestration.

For pointwise measurement ranges [Lⱼ,Uⱼ], define

    Mⱼ = min(max_{i≤j} Lᵢ, max_{k≥j} Lₖ).
    d = max(0, maxⱼ (Mⱼ − Uⱼ)/2).

Any no-valley sequence inside the ranges enlarged by ±e must be at least Mⱼ−e and at most Uⱼ+e, so e≥d. The sequence M increases up to a global maximum and decreases afterwards. M−d fits all enlarged intervals and proves attainability. With nonnegative measurements, clipping its negative values at zero preserves feasibility. For a prescribed peak replace M by left prefix maxima up to the peak, right suffix maxima afterwards and their larger value at the peak. Take the smallest radius for the three allowed peaks. Linear programs over every possible peak independently check both constructions on 56 cases. This solves distance to a necessary shape restriction. A shape-compatible sequence may fail other binding constraints.

### Testing the theorem on measured reporter responses

The [source study](https://pmc.ncbi.nlm.nih.gov/articles/PMC9127470/) already identified suppression and context dependence. The new comparison applies a quantitative bound to those measurements. The [CaltechDATA deposit](https://data.caltech.edu/records/4ry4k-5gf89) contains the processed MATLAB array `P_data_processed.mat`. Only that numeric member is read from the analysis ZIP, checking its CRC. The code uses the seven context entries, 45 off-diagonal pairs per context and 10 self-pairs per context. This panel covers BMP2, BMP4, BMP5, BMP6, BMP7, BMP9, BMP10 and GDF5, GDF6 and GDF7. It contains neither an activin series nor patient treatment data.

In each processed array the first column is a blank, followed by the nine ordered response measurements. The last track matches the across-track median on all profiles used. The recorded single-ligand concentration grids confirm the path and the corner index. Divide all responses in each context by the maximum median across its 55 pair profiles. For a repeat envelope use the smallest and largest available track value at each position. The tracks can include technical repeats and share processing. Envelopes have no nominal confidence level. The analysis treats one profile as one curve and uses no independent-patient inference.

Nine of 315 distinct-ligand envelopes need positive expansion for a no-valley fit. One of 70 self-pairs needs expansion of just over 0.0005. All nine distinct-pair gaps exceed the largest self-pair gap. Three exceed 0.01 and one exceeds 0.05. The strongest, BMP4 with BMP10 in the source's d1 context, needs 0.1628 on the scaled data and 0.1519 on the unrescaled data. All three complete unrescaled tracks show the valley. Six of seven contexts include unrescaled profiles, totaling 270 distinct pairs. Restricting the peak to the two endpoints or the corner excludes 11 of the 315 processed envelopes. Even a reproducible contradiction can reflect the assay or the free-concentration assumption. It need not identify a receptor interaction.

### What two pools can explain and what they predict

With normalized concentrations x,y in [0,1], a constructive alternative is s = x/(1+x+ky) + y/(1+y+kx). It has value 1/2 at (1,0) and (0,1), and 2/(2+k) at (1,1). A value k>2 permits a valley. Each term corresponds to one active ligand and a competing inactive ligand in one receptor pool. This is a dimensionless witness, with no inference about a patient's affinities.

For each curve let A,C,B be the positive observed responses at the two ends and corner in that order. Predict the other six positions, using each ligand's recorded concentration as a fraction of its own maximum.

- The fitted one-pool example is (Ax+By)/(1−t+t(x+y)), where t is (A+B)/C−1 clipped to [0,1]. It matches both ends and fits the corner whenever that value is in the range [(A+B)/2,A+B]. A second fixed example sets t=1/2.
- The two-pool example is (1+g)[Ax/(1+gx+hy)+By/(1+gy+hx)], with h=(1+g)max(0,(A+B)/C−1). It sets the cross-competition parameter only from those three anchors. The first comparison takes g=1. It is an effective response model and treats the rescaled readout as approximately linear.
- Stepwise interpolation joins A to C and C to B by equal increments in recorded point index. A saturating interpolation alternative replaces fractional progress along each leg by (1+g)t/(1+gt), with t the smaller relative concentration.

For the two models with a free g, select it by mean absolute error over 91 fixed log-spaced values from 10⁻³ to 10⁶, excluding the tested pair, the tested context or both. Excluding both leaves 264 training curves for each test curve. The training normalization uses only anchors within each context. Final errors use the common context scale, with no tuning on the target curve's six intermediate measurements. Source preprocessing, including plate rescaling and concentration choices, predates this split. This is an interpolation check within released assays. It cannot certify prediction of an unseen ligand, a different experiment or a drug response.

Across 1,890 intermediate positions the two-pool mean absolute error fell from 0.0587 to 0.0484 when tuned outside both test groups. Its mean absolute error was lower than linear interpolation on 133 of 315 curves and in three of seven contexts. The simple linear benchmark still averaged 0.0422. Examination restricted to shape violations selects on the test outcomes and is purely descriptive.

### BMP9 and BMP10 in a second endothelial assay

Use the released log₂ contrasts and reported adjusted p values in [Table S3 of the human umbilical vein endothelial cell study](https://pmc.ncbi.nlm.nih.gov/articles/PMC10910747/). The 9,891 and 10,453 technical tracks overlap at 7,565 identifiers, giving 12,779 in the union. Technical repeats share biological material. Each direct BMP10-versus-BMP9 contrast equals the difference between the two treated-versus-control contrasts within rounding. The reported flag uses adjusted p<0.05 and absolute log₂ change ≥0.1. This recovers 350 and 331 flagged sites with 262 in common. The published r=0.963 reproduces on their union of 419. All sites give 0.732 and the unflagged sites give 0.531. The paper takes overlapping-site estimates from a combined fit and other sites from their available track. Reapplying Benjamini-Hochberg once to the whole union is a different correction. For the direct contrast the lowest released adjusted p is 0.0658 and the lowest pooled adjustment is 0.111. No equivalence margin was tested.

A shared untreated control mechanically raises agreement. With independent group errors of variances V₉, V₁₀ and V₀ and no biological effects, the two differences have covariance V₀ and correlation V₀/√[(V₉+V₀)(V₁₀+V₀)]. Equal variances give 1/2. This example does not assign the measured correlation to noise. The intact complement of reported sites includes heterogeneous effects and selection. Cross-track correlations of the two same-ligand contrasts are 0.657 and 0.653, while the direct difference gives 0.370. All three reported SMAD1 rows pass both single-ligand criteria. None of the seven YAP1 and six WWTR1 rows do. Coverage and time limit interpretation. These data cannot prove equal long-term pulmonary effects.

## 2–4 · Which BMP quantity was measured?

### Explicit non-identifiability and a conditional inverse

Let r be the observed post/pre ratio, T the post/pre total immunoreactive antigen ratio, a the free-binding species divided by its apparent Kd, and ε the fractional contribution of the bound form relative to the free form. Under a one-site equilibrium with corrected signal,

    y(x) = T [ ε + (1−ε)/(1+a x) ].

Here x is a known multiplicative factor on the free binding species, with total antigen already corrected for the scaling. At x=1 a single r does not determine three parameters. Even fixing T=1 and ε=0, inferred free binder is Kd(1/r−1). Taking the reported −0.28 and −0.63 as log₂ changes and using 7,480 and 77.4 pM gives inconsistent values. This is a conditional contradiction using different sources of aggregate data. The numbers are not measured free drug in the participants. A common ε, a total-antigen shift and a multicomponent pool are distinguishable only with extra information.

For x₁>x₂>x₃≥0, set d₁₂=(y₂−y₁)/(x₁−x₂) and d₂₃ similarly. Then dᵢⱼ=T(1−ε)a/[(1+a xᵢ)(1+a xⱼ)]. For positive finite a, T>0 and ε<1,

    R = d₂₃/d₁₂ = (1+a x₁)/(1+a x₃)
    a = (R−1)/(x₁−R x₃).

With a determined, fit y=B+C/(1+ax) using any two points, recover T=B+C and ε=B/T. Flat data are singular. An inverse with a≤0, T≤0 or ε outside [0,1] violates the model. The ratio is unstable for small secant differences and near its upper limit. `bmp_inverse.csv` explores independent proportional Gaussian errors and reports both physical fits and recovery accuracy. `bmp_mixture_failure.csv` shows how an additional binding component biases the single-class inverse even if a withheld point is close. An independent bioactivity measure and longitudinal clinical data are still needed.

### Exchanging response timescales

For τ₁ x′=u−x and τ₂ z′=x−z with matched equilibrium initial conditions, eliminating x gives

    τ₁τ₂ z″ + (τ₁+τ₂) z′ + z = u.

Permuting τ₁ and τ₂ leaves the entire output z unchanged. The two hidden trajectories differ by (τ₂−τ₁)z′. With equal Gaussian error variance the expected discrimination from one observation of x is proportional to the squared difference. A late observation after both states settle has essentially no timing information. This is a linear counterexample. It does not stipulate which timescale is longer in a patient.

## 5 and 24 · Tissue turnover and feedback

### Persistent fraction and time to recovery

With initial normalized burden one, a fixed fraction F, residual production fraction u and an exponential releasable component with half-life H, let L=F+(1−F)u. Then X(t)=L+(1−L)2^(−t/H). For a goal g<1, the earliest finite crossing is H log₂[(1−L)/(g−L)] if L<g. If L=g it is a limit, and L>g is incompatible. The claim is conditional on a genuinely persistent component. Observed expression does not supply F, H or u.

### Sharp threshold in a reduced feedback system

Let F(x)=x²/(1+x²) for x≥0. Consider x′=a+gF(x)−x. Equilibria satisfy a=x−gF(x). Since F′(x)=2x/(1+x²)², its maximum is 9/(8√3) at x=1/√3. For g≤8√3/9 the equilibrium map is monotone. Above that value, the two positive turning points solve (1+x²)²=2gx. Three positive roots require a positive drive strictly between the fold levels. Stability in one dimension requires gF′<1.

For the lagged RV reserve example, x is normalized dilation and L is a lumped loss of perfusion support,

    x′ = a + gL − x
    τL′ = F(x) − L.

The same folds apply. At finite positive τ the Jacobian has trace −1−1/τ and determinant (1−gF′)/τ. Thus the middle root is a saddle and the outer roots are attracting. This lumping deliberately omits anatomic detail. It is an existence test for a mechanism of abrupt transition. The variables are distinct from the separate matrix-turnover example.

For a pulse drive above the upper fold and τ=0 the critical duration is the integral from the lower root to the saddle of 1/[a_pulse+gF(x)−x] dx. For finite τ, `src/rvphysics.py` follows the stable manifold backward from the saddle and intersects it with the driven trajectory. Off-diagonal derivatives are nonnegative. The driven trajectory starting from the lower equilibrium is increasing and the saddle's stable curve is decreasing in the relevant region. This gives a single crossing for the tested regimes. Perturbing the crossing time to either side checks the subsequent direction of motion. At the separatrix return takes arbitrarily long. Finite-time proximity to a high state is not a diagnosis of irreversibility.

## 6–9 · Subgroups, families and ascertainment

Four unknown class risks mapped to one known weighted mean have a three-dimensional nullspace. Multiple studies give a composition matrix W. Its rank, rather than a universal count of missing directions, determines the linear information. Under symmetric label mixing the matrix is (1−4e/3)I+(e/3)11ᵀ. A vector summing to zero is multiplied by 1−4e/3. An inverse multiplies the variance for an equally noisy observed contrast by the reciprocal square. With unequal prevalence, the observation operator must additionally account for conditional group membership.

At fixed horizon a homogeneous cumulative hazard H gives risk 1−exp(−H). Multiplication by h maps risk p to 1−(1−p)^h. To target q, h=log(1−q)/log(1−p). Interpreting −log h as a barrier shift requires an assumed exponential rate law with fixed prefactor. With independent mean-one gamma frailty of variance v the marginal survival is (1+vH)^(−1/v), yielding h=[(1−q)^(−v)−1]/[(1−p)^(−v)−1]. These are fixed-horizon theoretical contrasts. No competing mortality model or molecular energy scale is implied.

An independent symmetric sign per family gives 2^n equally likely sign patterns. The positive and negative all-aligned patterns attain the two-sided minimum 2^(1−n) for nonzero effects. The power search evaluates both tails of the exact binomial rejection region under a specified true sign probability. The first size crossing 80% need not imply monotone power at the next size. Exchanging individual carrier roles within families requires a stronger null and can yield different attainable p values.

### Why different diagnosis frequencies could affect apparent prognosis

Let U be standard normal and select cases when U exceeds qₛ with pₛ=P(U>qₛ). Suppose the instantaneous rate is proportional to exp[β(U−1)+δ I(male)]. With δ=0, completing the square gives

    R = [survival_normal(q_m−β)/p_m] / [survival_normal(q_f−β)/p_f].

For q_m≥q_f and β≥0 the male selected group stochastically dominates the female group. The tail ratio is at most one, so 1≤R≤p_f/p_m. The upper bound is approached as β grows. This proof is for the instantaneous ratio under nested selection. A fitted Cox hazard ratio need not have the same formula because the mix of surviving patients changes.

For the finite-horizon example, integrate the selected normal densities and exponential survival terms to get group risk-set masses and event densities. Set the expected Cox score, the integral of observed male event density minus the fitted male risk-set fraction times total event density, to zero. `src/population.py` uses quadrature and one-dimensional root finding. Selection-only and direct-only examples share a target by construction. The carrier penetrances and broader PH prognostic estimates belong to different populations. Combining them here is a feasibility demonstration.

### A recoverable covariance in carrier pressure-volume summaries

Suppose each person has arterial elastance A, end-systolic elastance E and reported coupling C=E/A with the same definitions, same people and unweighted means. Then the sample covariance is n/(n−1) times [mean(E)−mean(A)mean(C)]. Dividing by the product of SDs gives the implied sample correlation. For the DOLPHIN-GENESIS published summaries this is approximately −0.971 in the historical control sample and −0.609 in carriers. Enumerating all rounding corners for the displayed two decimals and intersecting with [−1,1] gives outer bounds. Coupling shares its denominator with A, so a negative correlation is partly mathematical. No individual covariance is recovered if definitions or subsets differ.

The 21 controls for imaging and the 15 historical controls for pressure-volume analysis are distinct comparison groups. In the 22 measured carriers a mean 1.36 leaves six unmeasured among 28. Closing the gap to the historical control mean 2.24 would require an average (28×2.24−22×1.36)/6 in those six. This calculation neither removes referral bias nor validates prediction of the two reported conversions.


## 10–12 · Genetic association, linkage and colocalization

### Coordinates and quality checks

The archived lead is rs2277381 at GRCh38 12:51912243 C/G. Its GRCh37 coordinate is 12:52306027. We required a unique positive-strand lift and single-base alleles and discarded ambiguous duplicate joins. Betas and frequencies are oriented to the alternate allele after checking the BOLT ALLELE1 convention. The European comparison drops low-confidence rows and BBJ requires imputation INFO ≥0.8. A palindromic C/G marker still deserves an orientation sensitivity. The nonpalindromic proxy rs12578436 at GRCh38 12:51911916 G/A was selected using European reference linkage. See `genetic_external.csv`, `genetic_traits.csv` and `ld_population.csv`.

The 1000 Genomes Phase 3 tabix linear index permits exact reads of the local reference interval. We used the assigned superpopulation group and the Japanese reference subset separately. The Japanese subset is contained in the East Asian panel. No participant-level genetic data are exported. Where the causal model is Y=βX+error with uncorrelated error, the regression slope on proxy Z is β corr(X,Z) SD(X)/SD(Z). Thus portability can fail through allele frequency, correlation or unmodeled genetic context. Rare alleles make sample correlations unstable.

With raw compatible units hematocrit is proportional to red-cell concentration times mean cell volume and hemoglobin to concentration times mean hemoglobin per cell. A uniform plasma-volume change alone would not directly change average cell size or hemoglobin per cell. The observed directions for red-cell indices and platelets do not fit that simple story. The BBJ statistics use trait-specific scales, transformations and sample sets. The standardized betas cannot be added as raw log-scale effects. Blood indices are correlated and algebraically related, so a count of nominally positive traits is not a count of independent replications. The eight extension tests use Holm control within the fixed lead. The same calculation for the proxy checks direction.

### Single-signal calculation

The GRCh38 comparison window is ±500,000 bases around 12:51906908. Let z=b/s, where b and s are effect and standard error, and let the normal effect prior have SD w. The marginal approximate Bayes factor has

    v = w²/(w²+s²)
    log BF = [log(1−v) + v z²]/2.

For BF vectors A and B on the same variants, unnormalized hypothesis weights are

    H0 = 1
    H1 = p₁ Σ Aᵢ
    H2 = p₂ Σ Bᵢ
    H3 = p₁ p₂ Σᵢ Aᵢ Σⱼ≠ᵢ Bⱼ
    H4 = p₁₂ Σᵢ Aᵢ Bᵢ.

We use p₁=p₂=10⁻⁴ and vary p₁₂ and w. Prefix and suffix log sums avoid cancellation in H3. Conditional on H4 the shared variant masses are proportional to AᵢBᵢ. A high region-level H4 can be spread across many variants. These are normalized model weights, with no correction for sample overlap, horizontal pleiotropy, tissue mixtures, or departures from a single driver. GTEx releases and INTERVAL releases overlap. Colocalization in a large blood sample and a small lung sample is not a direct test of the difference between tissues.

### Two potential signals per trait

`src/multisignal.py` implements a separate finite Bayesian sensitivity calculation. It enumerates the empty set, each singleton and every unordered pair on the matching common-variant set for that comparison. For variant subset S, assume a marginal-score covariance matrix R and approximate standardized effects with independent prior SDs dᵢ=w/sᵢ. Let D=diag(dᵢ), G=I+D R_SS D and q=D z_S. Integrating a multivariate Gaussian score likelihood gives

    log BF(S) = (qᵀG⁻¹q − log det G)/2.

This is conditional on a common-sample linear-score approximation and an accurate population correlation matrix. It is not a direct analysis of the original genotypes. Individual trait configurations have weights (10⁻⁴)^|S| BF(S). Normalize each trait separately. For posterior inclusion probabilities rᵢ and sᵢ in the two traits and exact two-variant posterior masses Pᵢⱼ and Qᵢⱼ, define

    h₂ = Σᵢ<ⱼ Pᵢⱼ Qᵢⱼ
    h₁ = Σᵢ rᵢ sᵢ − 2 h₂
    h₀ = 1−h₁−h₂.

The identities follow by counting the number of shared variants in independent configuration draws. Reweight (h₀,h₁,h₂) by (1,κ,κ²), where κ=p₁₂/10⁻⁸, and normalize. This exactly reduces to the preceding H4 model when pairs are disabled. The implementation checks this on every comparison and compares the optimized overlap algorithm with explicit enumeration and dense covariance solves on ten small random problems.

Both reference groups must have minor-allele frequencies ≥2.5% and the blood trait's study and reference allele frequencies must differ by <0.12. We compare EUR expression linkage to EUR, EAS or JPT blood-trait linkage. In sensitivity runs R becomes (1−s)R+sI. Perfect reference linkage with unequal observed z scores can induce enormous apparent evidence for two contrasting effects in a nearly singular direction. The reference panels are finite and the studies include imputation and sample differences. `ld_mismatch.csv` quantifies this issue. `ld_thinning.csv` retains markers in three fixed orders, rejecting a candidate if r² to an already retained marker in either reference exceeds or equals 0.95 or 0.99. Removing variants also changes the model space and effective prior. The range is a model sensitivity, not a confidence interval. No shrinkage value or tag order is selected as truth.

### Independent checks of eight additional blood traits

The [Pan-UKB summary statistics](https://pan.ukbb.broadinstitute.org/downloads/) from UK Biobank project 31063, used under CC BY 4.0, were filtered and reanalysed here. Attribution goes to [Karczewski, Gupta, Kanai et al.](https://doi.org/10.1038/s41588-025-02335-7) and the Pan-UKB team. The UK analysis reads BGZF regions using Tabix index offsets and checks the REF and ALT alleles at the two lifted positions. The reports use the ALT allele, estimated beta and 1.96 standard errors either side. They take the p value from the reported negative base-10 logarithm. The code reproduces the two archived European estimates using fresh regional reads. The Japanese comparison comes from [BioBank Japan](https://pheweb.jp/downloads). Trait definitions, assay handling and normalizations can differ across releases. Effect sizes are on study scales.

Hematocrit and hemoglobin were the original signals. The eight-trait extension comprises red cell count, mean cell volume, mean cell hemoglobin, mean cell hemoglobin concentration, platelets, white cell count, albumin and total protein. Its regional marker and trait set were selected after studying the original signals. For each additional trait take the larger of the two two-sided p values at that marker, or 1 for discordant signs. Under the null that at least one population effect is zero, this test can only reject if a true-null p value is below the threshold. This does not require independent population estimates. Apply Holm step-down adjustment across those eight tests. The non-palindromic marker is a sensitivity check of the lead, with the same eight tests and its own correction. It shares much of the information with the lead. The two original UK estimates overlap the archive.

A separate exploratory UK family includes red cell distribution width and seven reticulocyte or red cell volume measurements. Holm adjustment is again within a marker, ancestry stratum and family. The six UK strata and two markers have separate corrections. Low-confidence tests receive 1 in the within-stratum family. Inverse-variance summaries and Cochran Q across strata are diagnostic. Small strata limit power to detect heterogeneity and study-defined ancestry categories cannot specify a person's genetic background.

### Causal boundaries

The archived ACVRL1 expression instrument shows very small blood-trait p values. The same archived row set gives p≈0.133 for PAH and no aligned lead for one epistaxis GWAS. A nominally associated SNP need not act solely through the assigned gene. Mendelian randomization additionally requires relevance, independence of confounders and exclusion of other causal routes. Colocalization addresses a linked-variant alternative under a specified prior and never proves all three conditions. A developmental genetic effect is not interchangeable with a time-limited therapy. Gene validity classifications are distinct from predictions for any individual variant.

## 13–19 · Cells, tissue and metabolism

### Aggregating switches

For independent Bernoulli variables Xᵢ with probabilities pᵢ, the generating polynomial of their sum is Π[(1−pᵢ)+pᵢz]. Ignore deterministic terms or shift the answer by the number fixed at one. The remaining roots are real and negative. Newton's inequalities imply log-concavity of the coefficients after binomial normalization and hence of the probabilities themselves, with no internal zeros. This implies unimodality allowing a plateau. A common affine change of state preserves that shape. Distinct weights replace z by z^wᵢ for integer weights and the proof no longer applies. The two-switch and 25-switch counterexamples are exported as `aggregate_modes.csv`.

In the spatial calculation, raw counts and empirical negative controls are distinguished from processed normalized expression. The primary panel contrast averages repeated regions within a person by region type and compares the resulting paired means. It uses all 2¹¹ within-person sign changes of the difference under symmetry about zero. The test uses magnitudes as well as signs. It is not the binomial sign-test p value for nine positive signs. The interval is a paired t approximation. The public 220-region matrix and the published analytic cohort of 211 are distinct. Our code reconciles the supplied DCC counts including absent probe entries represented by zeros. We do not infer which additional filters the authors used from the region labels.

Gene sets chosen to resemble the panel in expression, variability and detection are a specificity diagnostic. Their score distribution is not an independent collection of disease studies. A matched-panel fraction can be large while a paired p value is small, because the two null hypotheses differ. The dilution experiment mixes in linear normalized abundance before logarithms. Its pure endpoint and the primary contrast have different standardization and aggregation orders. A log ratio to lineage markers can itself change under disease. It is a sensitivity analysis for composition, not a cell-count adjustment.

### Why zeros and truncation can both mislead

A count is modeled as conditionally Poisson with rate equal to observed depth times latent concentration. A single gamma-distributed latent concentration produces a negative binomial distribution with mean μᵢ and variance μᵢ+μᵢ²/k. Each group has its own fitted rate and shape. Simulations hold depth fixed. The same dip statistic is applied to observed and simulated readings. A large mass at a boundary and many ties violate the usual smooth reference. Removing all zeros instead analyzes a zero-truncated distribution whose mixing weights depend on the probability of detection. Neither procedure by itself proves two transcriptional attractors. The fitted-null simulation is a parametric diagnostic without a held-out donor guarantee. The power experiment uses a distinct two-component generator, with results specific to the stated parameters.

### Decomposing abundance across lineages

For each between-group donor pair expressed as a mixture of lineage abundances xᵢ and RNA shares wᵢ, use the exact symmetric identity

    Σ w₁ᵢ x₁ᵢ − Σ w₀ᵢ x₀ᵢ
      = Σ (w₁ᵢ + w₀ᵢ)(x₁ᵢ − x₀ᵢ)/2
      + Σ (x₁ᵢ + x₀ᵢ)(w₁ᵢ − w₀ᵢ)/2.

The first term reflects changes within the named classes and the second changes in RNA mixture. The decomposition uses RNA fractions, so it does not identify cell numbers or cell-intrinsic transcription after capture bias. Feature names and donor alignment are checked before pooling. In the spatial RV assay the seven target genes were absent. Natriuretic expression and local neighborhoods are a separate analysis. Neighboring cells are not independent patients.

### Selection, recruitment and metabolism

For selective expansion f′=s f(1−f), logit f(t)=logit f₀+st. A recruitment model f′=b(1−f) gives f(t)=1−(1−f₀)exp(−bt). For every endpoint f(t)>f₀ and positive time each has a positive rate reproducing it. Morphology or an endpoint cell fraction alone cannot date a clone. A disease-associated cell state need not be a change of lineage.

The reduced resource model uses five nonnegative variables for glycolytic ATP flux, three oxidative substrate oxygen rates and oxygen consumption unrelated to ATP production. Its first two linear constraints are total oxygen (0,1,1,1,1) and illustrative ATP yield (1,5,106/23,4,0). The witness (20,8,5,4,3) fixes both totals. Linear programs bound each component, adding independent readouts one at a time. Assumed yields and caps are illustrative. Protein abundance, unlinked respirometry and RNA levels cannot fix all these fluxes. No genome-scale flux model or therapeutic metabolic rescue is claimed.

See the companion RNA note for TGFBI and miRNA assay definitions, counting and failure modes.


## 20 · What a pressure summary can and cannot tell us

### Exact domain of the two-element circuit

Measure time in beat periods with unit cycle length. Let p be pressure above a constant wedge pressure, u=R times instantaneous forward flow, and k=RC/T>0 with consistent units. With R in WU, compliance C in mL/mmHg and period T in seconds, k=0.06 RC/T. Assume a periodic absolutely continuous pressure trajectory satisfying

    k p′ = u−p,   0 ≤ u ≤ H,   min p = B,   mean p = M,   max p = A,

with 0<B<M<A<H. Recovery of k from summary statistics is a set problem. Define

    L = log(A/B)
    U = log[(H−B)/(H−A)]
    I₀ = L+U
    I₁ = H U
    I₂ = H [H U − (A−B)].

For any nonnegative continuous function g, split one cycle at the trough and peak. On the net ascent, g(p) ≥ k g(p)p′/(H−p), also when p′<0. On the net descent, g(p) ≥ −k g(p)p′/p. Integrating gives

    integral over one beat of g(p(t)) dt
      ≥ k integral from B to A of g(p) [1/(H−p) + 1/p] dp.

Thus every possible pressure distribution spends at least the indicated mass at each pressure level in the sense of measures. The moments of this compulsory part for g=1,p,p² are kI₀, kI₁ and kI₂. Applying the inequality to 1, p−B and A−p proves the sharp upper bound

    k_max = min{1/I₀, (M−B)/(I₁−B I₀), (A−M)/(A I₀−I₁)}.

Equivalently the second denominator is (H−B)U−B L and the third is A L−(H−A)U. All are positive. Necessity does not assume a single rise and fall.

For sufficiency, drive the rise with u=H for kU, then descend with u=0 for kL. The remaining time w=1−kI₀ has a required first moment j=M−kI₁. The bounds guarantee B w≤j≤A w. Hold the pressure at A for (j−Bw)/(A−B) and at B for the remaining time, with u equal to the respective pressure. This attains the extrema and mean for every admissible k. With no flow for a contiguous fraction at least D of a beat, pressure declines by the factor exp(−D/k), hence k≥D/L. The construction already includes a zero-flow segment of length kL. A feasible positive k therefore exists exactly when this lower constraint and the upper bound are compatible. With H≤A a nonconstant periodic trajectory cannot reach A in finite time. The H→∞ limit can require impulse-like rises and is a closure statement.

### Sharp power bounds and an inverse

Power is the average of the pressure gradient times flow. Multiplying the circuit equation by p and integrating over a period eliminates the total derivative. Consequently, relative to steady gradient power,

    P / P_steady = mean(p u)/M² = mean(p²)/M² = 1 + Var(p)/M².

The compulsory pressure arcs in the preceding proof leave a residual measure of mass w and first moment j on [B,A]. Its second moment is at least j²/w by Jensen and at most (A+B)j−ABw because (p−A)(p−B)≤0. Thus

    [kI₂ + j²/w] / M²  ≤  P / P_steady  ≤  [kI₂+(A+B)j−ABw] / M².

When w=0, both residual terms are zero. The lower bound is attained by holding at j/w on the rise. The upper is attained by holds at the endpoints. Mixing the holds attains every intermediate moment while keeping the fastest descent intact. This proof includes the contiguous no-flow constraint. As k increases, a larger compulsory measure leaves fewer possible distributions. Hence the widest exact bounds occur at the smallest allowed k. If D=0, k=0 is a limit, with variance between zero and (A−M)(M−B).

A separate power or variance measurement can tighten the range for k. The upper power bound is linear and decreasing in k. The lower bound is increasing because the forced arc away from M increases, and the residual mean correction is nonnegative and increases. The code solves the applicable boundary for k and checks feasibility. This still does not identify a unique compliance or myocardial reserve.

`src/wave_energy.py` checks the formulas in 90 random settings using numerical quadrature, a residual-moment linear program, direct pressure and power integration on both witness paths, and an inverse check. The largest numerical discrepancy among these checks is below 10⁻⁶. In the 28 pressure-ordered records of the mixed PH CMR study, H=4M and D=0.5 leave 26 feasible records. The medians of their lower and upper excess-power bounds are 13.8% and 23.9%. These are separate medians under chosen flow assumptions, not estimated individual workloads or confidence limits. With no minimum zero-flow time the corresponding lower limit is zero. Changes in wedge and flow limits are reported.

### A stronger waveform assumption can be falsified

With constant inflow only during the first fraction f of the beat, the diastolic decay fixes k=(1−f)/L. Let h be the systolic flow input multiplied by R and x=fL/(1−f). Periodicity requires h=A+(A−B)/(exp(x)−1), and the predicted cycle mean is f h. It increases continuously from the logarithmic mean (A−B)/L to A. To see the monotonicity, the rising pressure normalized to its duration is B+(A−B)(1−exp(−xz))/(1−exp(−x)) for 0≤z≤1. This is increasing in x at fixed interior z, since its normalized exponential density shifts toward zero as x increases. The rise average is at least the arithmetic mean, whereas the fixed decay average is the smaller logarithmic mean. Increasing f increases both the weight and average of the rise.

Thus M at or below the logarithmic mean is incompatible with positive finite f in this model. `src/wave.py` checks this prediction under pressure rounding and wedge shifts, and verifies the forward solution by integration. A failed check can reflect units, measurement timing, wedge fluctuation, a nonrectangular ejection profile or omitted characteristic impedance. It does not declare a patient's measurements physiologically impossible.

## 21–25 · Ventricular mechanics and interpretation

If membrane behavior identifies E h, a positive scale function c(t) leaves observations invariant under (E,h)→(cE,h/c). In log coordinates a second independent observable Eᵅhᵝ produces a 2 by 2 matrix with rows (1,1) and (α,β). Its determinant is β−α. This is the exact invertibility condition in the power-law approximation. If h is measured directly with log-SD σ_h independent of the product with log-SD σ_m, the log-modulus SD is √(σ_h²+σ_m²). Multiple pressure samples add information only if the constitutive assumptions or an independent spatial measurement break the symmetry.

Let geometric stroke volume be SV_g=EDV−ESV and effective forward stroke volume be (1−r)SV_g with regurgitant fraction r. Define Ees=P_es/(ESV−V₀) and Ea=P_es/SV_forward. Their ratio equals (SV_g/ESV)(1−r)/(1−V₀/ESV). Using (P_es−W)/SV_forward instead increases that ratio by the factor 1/(1−W/P_es). Defining Ea on total stroke volume also changes the identity. SV_g/ESV=EF/(1−EF) holds identically when the same geometric volumes are used. TAPSE also depends on the fraction of total contraction occurring longitudinally, which can change after surgery. None of these algebraic cases is a direct validation of Ees/Ea.

For multibeat pressure-volume data with fixed contractile state, known end-systolic volumes and independent homoscedastic pressure error σ, the straight-line slope has SD σ/√Σ(Vᵢ−V̄)². A narrow volume span makes even a full-rank experiment imprecise. Volume error, curvature and changing loading conditions add uncertainty beyond this ideal calculation.

## 26 and 29 · Partition of resistance and fluid reserve

Represent the circulation as upstream and downstream resistances Rᵤ and R_d, total R, with baseline flow Q and downstream wedge W. The pump pressure falls at slope B≥0 with flow and the wedge rises at slope S≥0. Let u and v denote nonnegative reductions of Rᵤ and R_d respectively, with u+v<R. Let δ_A and δ_L shift the pump and left-filling pressure intercepts. Writing the two steady balances and subtracting gives

    ΔQ = [Q(u+v)+δ_A−δ_L]/[R+B+S−u−v]
    ΔW = δ_L+S ΔQ
    ΔP_interface = δ_L−Qv+(R_d−v+S)ΔQ.

For zero offsets and u+v>0, the sign of the last line is the sign of (R_d+S)/(R+B+S)−v/(u+v). A fall in total resistance is therefore compatible with either sign. Omitted distributed compliance and nonlinear vascular recruitment can change the magnitude. If anatomy is not known at all, P_interface can range from W to W+QR with the same measured total resistance.

In a linear fluid balance with extra steady filtration proportional to a pressure increment, let z be the steady increment divided by remaining reserve and τ the response time. Accumulated excess relative to reserve is z(1−exp(−t/τ)). It first reaches one at −τ log(1−1/z) for z>1. A permeability change, oncotic pressure and drainage can all alter the unknown reserve. This illustration does not supply a clinical safe threshold.

For transition ascertainment, if an event makes repeat testing a times as likely, observed proportion r maps to a marginal fraction r/[a(1−r)+r]. This is a sensitivity equation conditional on a. The noise calculation holds true PVR constant and adds independent Gaussian errors for the two visits. It cannot separate measurement variability from physiology in individual records.

## 27 · Regional oxygen transport

For each region assume a common limiting oxygen content C*, incoming venous content C_v and transfer law Cᵢ=C*−(C*−C_v)exp(−Gᵢ/qᵢ). At fixed oxygen use V and total flow Q, write U=Σ qᵢ[1−exp(−Gᵢ/qᵢ)]. Then C_v=C*−V/(10U), C_a=C_v+V/(10Q) and delivery=10 Q C_a for L/min and mL/dL. The power of ten converts volume units. Scenarios with inadmissible content are excluded.

The second derivative of q[1−exp(−G/q)] is −G² exp(−G/q)/q³ for q>0. Equal marginal gains therefore give the unique maximum at qᵢ/Q=Gᵢ/ΣG. At fixed Q an increase in U helps both content and delivery. When Q changes, their rankings can differ. The effective G reflects a reduced exchange law and is not a full ventilation-perfusion distribution, red-cell equilibration model or alveolar gas equation.

## 28 · Sharp residual-load bounds

Assume baseline R₀=R_b+M+D and follow-up R₁=R_b+(1−c)M+D+δ. M is removable burden, D baseline distal burden, and R_b is a fixed background. Require M,D,D+δ≥0, c∈[f,1] with 0<f≤1 and |δ|≤ε. Write Δ=R₀−R₁. Necessarily R₀,R₁≥R_b and

    max(0,Δ−ε) ≤ M ≤ min(R₀−R_b, (Δ+ε)/f).

For sufficiency choose C=cM between max(fM, Δ−ε, M−R₁+R_b, 0) and min(M,Δ+ε). The displayed inequalities guarantee these ranges overlap, including M=0 with C=0. Then δ=C−Δ, D=R₀−R_b−M. The code cross-checks both extrema with linear programs. The bounds are for a deliberately additive effective resistance model. Parallel beds, changing flow, recruitment and measurement error make assignment to a physical vessel less direct.


## 30–33 · Imprecise labels and mismatched cohorts

For prevalence π, sensitivity s and specificity c, positive predictive value is πs/[πs+(1−π)(1−c)]. To reach PPV t one needs c≥1−πs(1−t)/[(1−π)t]. Observed prevalence is (1−c)+(s+c−1)π. The latter is invertible when s+c≠1 if these quantities refer to the same target population. Near a sum of one, estimation is unstable. With true positives T and N unverified negatives, if at most fraction r of the latter have disease, sensitivity is at least T/[T+floor(Nr)]. All these formulas are conditional on the accuracy of the reference labels.

### What unpaired marginals do and do not determine

Let X and Y be empirical blood and tissue score distributions of sizes n and m. Standardize each using its own population variance, because the empirical distributions place mass 1/n and 1/m on the observations. Repeat each sorted X value m times and each sorted Y value n times. Pairing in the same order maximizes their product mean. Pairing in reverse order minimizes it. Exchanging any discordant pair increases the sum of products by the product of the two gaps. The discrete transport problem has the same extrema, since after multiplying mass by nm the row and column sums are integers and an optimal integral transportation plan exists. Convex mixtures fill the interval. `src/bounds.py` also solves both linear programs. This assumes hypothetical joint sampling with those marginals. It does not assert that the actual studies were exchangeable or generate invented patient matches.

### Imaging and cardiac index

Internal cardiac index prediction uses a common complete-case population for the prespecified model comparison, with the held-out outcome excluded from each regression. Cross-cohort analyses permit feature normalization within the target without outcome labels. Such normalization would require a target reference sample in practice. These are simultaneous association checks, not forecasts of later events. In the outcome studies, comparable pairs require an observed earlier event than the other person's follow-up time. Leave-pair-out comparisons remove both records before standardizing features and estimating a penalized Cox ranking model. This evaluates discrimination. It does not provide external survival calibration. Intervals for fixed markers and fixed predictions do not include all uncertainty from training or cohort selection.

### A linked test in 467 donors

The data used for the analyses described in this manuscript were obtained from: the [GTEx Portal](https://gtexportal.org/home/downloads/adult-gtex/bulk_tissue_expression.GTExv8) on 12/15/2026. The Genotype-Tissue Expression project received support from the NIH Common Fund and its participating institutes and centers, including NCI, NHGRI, NHLBI, NIDA, NIMH and NINDS. See the [GTEx Consortium atlas](https://doi.org/10.1126/science.aaz1776). This paragraph concerns the direct tissue analysis, separate from the archived expression-genetics inputs.

The locally recorded plan in `notes/locked_gtex.md` preceded the expression analysis. Source MD5 values for the public V8 matrix and both annotation files are fixed in the reader. Among 17,382 columns and 56,200 gene rows, 755 profiles have the tissue description Whole Blood and 578 are Lung. The first two tokens of the sample code identify donors. There are 467 exact matches with one profile per tissue. We use unique gene symbols, including the older CTGF and CYR61 labels for CCN2 and CCN1. In each tissue use log2(1 + TPM), then sample centering and standardization per gene, then the equal-weight mean across the seven. The primary statistic is Spearman correlation across donor pairs. A two-sided permutation test shuffles blood-lung correspondence with a plus-one correction. A 5,000-draw donor bootstrap recomputes both tissue scores, including standardization. All draws were valid. The interval quantifies sampling variation in a comparable selected population.

The primary estimate was 0.06923, with 2,665 of 19,999 absolute permutation correlations at least as large and a bootstrap interval from −0.0202 to +0.1588. Deleting any one donor gave 0.0636–0.0757. XIST and the erythroid marker mean gave correlations of 0.738 and 0.631. These checks show that the matched samples can share signal. A control on the X chromosome can respond to shared sex alone and cannot validate the donor mapping on its own. Excluding one marker at a time gives seven correlations between 0.0348 and 0.1190.

Technical sensitivities project both rank vectors off the same column space. Age band, sex and Hardy death classification enter as factors. Add collection center, RNA integrity and ischemic time in blood, then in both tissues. Shared center indicators can be redundant, so an orthogonal basis replaces the nuisance design without changing its span. Donor attributes leave 467 observations. Both full technical models use the same 460 complete records. The additional expression markers are HBA1, HBA2, HBB and ALAS2 for erythroid material and PTPRC, LST1 and CD3D for leukocytes, separately standardized within tissue and averaged by panel. These are sensitivity covariates. Conditioning on a shared biological pathway can remove part of the phenomenon being studied. HC3 intervals describe slopes of the standardized ranks, distinct from correlations of the residual ranks.

In a gene-set comparison, each panel member has 100 nearest candidates matched on log of mean and SD of log expression, both with offset 10⁻⁵, and arcsine square root of the detectable fraction in each tissue. Candidates need a unique symbol and SD above 10⁻⁶ in each tissue. All six matching variables use across-candidate SDs. Draw uniformly for each position and reject duplicates within panels. Across 20,000 such panels, 52.45% equal or exceed the signed primary correlation. This is a specificity diagnostic. Inspect the matching distances in `gtex_matching.csv`.

In the 460-donor prediction analysis, ordinary least squares receives either the single blood score, its seven separate genes, donor and blood technical variables, or their combinations. The predictors contain no lung quality data. Each train fold determines the gene means and SDs for both the target and the predictors. The train-fold mean of the standardized target is zero. For each of 20 shuffled tenfold partitions report 1 minus pooled test squared error divided by the squared error of that zero prediction. Medians are across partitions and their range describes split sensitivity. It cannot serve as a confidence interval. The equal-weight blood score failed to improve on the mean. Estimating seven separate coefficients recovered some signal, but neither approach improved the median performance of donor and quality variables alone. Variables available during tissue collection may be unavailable in clinical screening.

This directly tests same-person whole-blood and lung bulk expression. It does not resolve correspondence of PBMCs to microscopic pulmonary vascular lesions in a clinical PAH population. Cross-tissue covariance may arise from agonal processes, age, genetics or tissue mixture. The plan, analytic scope and code exclude reidentification and the package contains only aggregate GTEx outputs.

## 34–37 · Aggregate likelihood, adverse events and endpoints

With independent counts Yⱼ distributed as Binomial(nⱼ,pⱼ(θ)) and known nⱼ, the expected Fisher information is

    I = Σⱼ nⱼ/[pⱼ(1−pⱼ)] gradient(pⱼ) gradient(pⱼ)ᵀ.

This is the Gram matrix of a weighted observation Jacobian. Its rank is bounded by the number of scalar risks and model dimension. Adding people to the same counts cannot create new gradient directions at fixed θ. When the rank is constant in a neighborhood, the constant rank theorem gives the local fiber dimension. At an isolated singular point the scalar map θ→θ³ illustrates why first-order rank alone does not establish a global equivalence. Multiple independent strata per trial can yield a higher rank. A joint distribution with parameter-sensitive variance or timing may also carry information beyond one mean.

### Sharp marginal risk bounds

If group A has share w between 0 and 1, overall risk p=w p_A+(1−w)p_B and both risks lie in [0,1], then

    max(0,(p+w−1)/w) ≤ p_A ≤ min(1,p/w).

Both endpoints are obtained by solving for p_B. A rounded reported share is treated as exact for the illustration, with continuous probabilities, not an assertion about integer patient counts. A known treatment-arm benefit also fails to identify individual counterfactual benefit. If event risks are c and t under two strategies, the joint event probability can take any value between max(0,c+t−1) and min(c,t). The probabilities of benefit and harm are c and t minus the joint probability. No time-varying treatment effect is inferred from this binary example.

### Trial replay

Four parent trial margins are used for epistaxis. The open-label extension is excluded to avoid counting the same people again. `src/safety.py` inverts a deterministic trial-level feature from stored fold outputs. For the copula calculation it uses 8,192 scrambled Sobol draws with a shared normal factor, converts to marginals, and fits one overall scale by training-trial binomial likelihood for each held-out trial. The comparator called Independent comes from the archive. The simple comparator proportional to follow-up times one plus the two reported covariate fractions was chosen after seeing results. Trial-level mean absolute error is equally weighted by trial unless otherwise stated. The conditional binomial check keeps predictions fixed and does not create four new independent trials or recover clinical covariates.

### Order and surrogates

For a fixed average concentration in an abstract model, a concave instantaneous effect obeys mean f(X)≤f(mean X) and a convex cost has the reverse inequality. Thresholds need not behave monotonically under added variability. Under τy′=X−y, a constant input x over a unit interval gives y_end=x+(y_start−x)exp(−1/τ). Interchanging two periods changes the final value except in degenerate cases. No conversion to a human exposure or dosing schedule is used.

For random treatment A and independent zero-mean U and E, consider S=A+U and Y=bS+(1−b)(A+U)+E. Every b generates the same observational distribution (Y=A+U+E) including the treatment effect. Under an intervention that fixes S independently, the outcome derivative with respect to S is b. Thus randomized treatment, a strong prognostic biomarker and matching trial margins do not by themselves identify causal mediation.

### ASPIRE prediction and worst-case censoring

The split uses separately named training and testing files whose local identifiers restart. No identical full history was found across files. The source selected people with at least two measurements. Within each person, multiple observations in the same month were averaged. The main baseline comparison requires an observed month-zero walk. The secondary analysis conditions on being at risk at month 12 and retested between months 1 and 12. Its horizon is month 36 from origin, i.e. 24 months after that landmark. The two comparisons use different subsets. No training or transformation uses the test outcomes to set estimates. The Cox coefficient fit uses all eligible training follow-up and Breslow ties. It was checked against an independent statsmodels PHReg calculation.

Let G be the estimated survival function for censoring in the test set. At horizon H, an observed death by H receives weight 1/G(T−), an observation beyond H receives 1/G(H), and an earlier censored record has weight zero. With coarsened months deaths precede tied censorings in this calculation. A separate sensitivity varies the boundary convention. The IPCW Brier error is the weighted sum of squared event-probability errors divided by the full eligible number. The cumulative-dynamic AUC compares weighted event versus surviving pairs, counting ties by half. This marginal weighting assumes adequate censoring independence. Fixed-fit bootstrap intervals resample people, with paired test predictions. Refitting training samples additionally reveals instability. The rare functional-class stratum produced incomplete returns in unpenalized resampling. The ridge sensitivity uses a fixed penalty and 1,500 refits. No external center is claimed.

For two fixed forecasts aᵢ and bᵢ, the change in ordinary complete-sample Brier loss is

    dᵢ(y) = bᵢ²−aᵢ²−2y(bᵢ−aᵢ).

For each unknown binary y, take min or max of dᵢ(0) and dᵢ(1). Sum those contributions with the known ones and divide by n. These extrema are simultaneously attainable because each unknown label appears in only one summand. This is equivalent to considering all 2⁴⁵ assignments in the main landmark example. The bound is for the fixed, unweighted completed sample and cannot be transferred to the population, changed predictions or censoring before entry. The observed IPCW estimate and identification interval answer different questions.

## 38 · Sharp limits with missing panel members

A standardized gene z measured in n subjects satisfies 1ᵀz=0 and ‖z‖=√(n−1)=r. Let c have entries 1/n₁ for cases and −1/n₀ for controls. Then the absolute contrast is at most r‖c‖, attained for z proportional to ±c. For any number of absent genes, sum these bounds, add the measured standardized sum and divide by the intended panel size. For two unrestricted absent genes the attainable vector sum fills the centered radius-2r ball when the centered subspace has dimension at least two. This follows by adding opposite perpendicular components to half the desired vector.

### One absent gene and one partially observed gene

GSE42579 has six SuHx and six hypoxia animals for the primary comparison. Technical arrays are combined within animal after a probe-level median, using archive gene IDs, RefSeq and Ensembl identifiers with a conflict filter. Five panel genes are complete. YAP1 has no accepted match and one hypoxia animal lacks WWTR1. For the latter, fill the missing element temporarily with the mean of the observed entries, center and rescale to length r to obtain u. Center the indicator of the missing position and rescale to r to obtain v. These vectors are orthogonal. Every finite completion of that entry, after sample standardization, lies on

    z(θ) = u cos θ + v sin θ,   −π/2 < θ < π/2.

The extreme contrast in direction c on the closed arc is √[max(0,cᵀu)²+(cᵀv)²]. Negate c for the other end. An endpoint at ±π/2 is a limiting value. Add the radius-r support of the missing YAP1 gene. This gives the sharp closure of +0.446 to +1.336 on the seven-gene scale. Bounding the raw missing WWTR1 entry by its observed range is an additional sensitivity assumption.

### Ordering certificate

There are C(12,6)=924 ascending binary group sequences for a tie-free ordering. Within a group, assign animals in increasing order of their existing scores. This minimizes squared movement by the rearrangement inequality. For each ordering, project the base vector onto nondecreasing scores by isotonic regression. The distance is the minimum centered movement needed for that ordering, since projection preserves the mean. A distance strictly below the available radius allows a strict order by an arbitrarily small perturbation. For one missing gene, whose length must equal the radius, continue along any centered strictly increasing ray in that order until the distance equals r. Ties give midrank AUC between the extremes of their strict refinements.

At a fixed group ordering the attainable-order set is a union of closed order cones. Distance to the union is 1-Lipschitz. As θ varies, the base vector speed is r. A grid with maximum distance h to its nearest center can therefore underestimate reachability by at most rh in distance. The code refines the grid until all more extreme orderings are excluded by a positive margin and the reported endpoints have strict witnesses. This gives the exact attainable AUC limits 25/36 and 1 retaining measured entries. If both partially observed genes are discarded the limits are 18/36 and 1. The check with WWTR1 restricted to its observed range gives 29/36 and 1.

The two-sided permutation p-value witnesses use the same 924 assignments but a difference-of-means statistic, not AUC. The export stores normalized invented vectors explicitly labeled as mathematical witnesses. These are examples establishing non-uniqueness of significance, not optimized bounds on p, observed data, or proposed imputations.

## 39–40 · Distributed inference and completeness

If sites use the same design with common scaling and site indicators, sum A=Σ X_sᵀX_s and b=Σ X_sᵀy_s. For full rank, β=A⁻¹b. Return β and G=A⁻¹ to each site, where hᵢ=xᵢᵀGxᵢ and eᵢ=yᵢ−xᵢᵀβ. Sum the local matrices Σ xᵢxᵢᵀ eᵢ²/(1−hᵢ)². Premultiplication and postmultiplication by G yields the exact pooled HC3 covariance. Treating local leverages as global ones would be incorrect. The emulation includes an intercept, site, age, sex and systolic PA pressure to predict cardiac index. Nothing here guarantees privacy, site independence, common clinical definitions or robust performance at another center.

For pᵢ availability of each modality, the intersection probability is at most min pᵢ and at least max(0,1−Σ(1−pᵢ)). Nesting availability events reaches the upper end and making missingness disjoint or covering all people reaches the lower end. Independence instead gives the product. If an observed risk r is measured among fraction w, the full risk lies between wr and wr+(1−w) with unrestricted missing outcomes. Missing completely at random is an additional assumption, not a feature of the study design.


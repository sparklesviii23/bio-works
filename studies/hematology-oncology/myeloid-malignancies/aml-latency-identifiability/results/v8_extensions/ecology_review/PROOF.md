# Finite lower bound and sampling calculation

Use p for a true variant allele fraction (VAF). A carrier share equals 2p. For counts y of n put

    D(p) = 2 [ y log(y/(np)) + (n−y) log((n−y)/(n(1−p))) ].

Every reported count here has 0<y<n. D is nonnegative, convex in p and vanishes at y/n. The unrestricted saturation reference can only weaken exclusion. The total is the sum over observed entries. The logical exclusions below use subsets of the entries. Omitted entries may take any value allowed by the model.

## Why these inequalities cover the full constant-rate null

Under a six-type tree, marker mass equals the sum of masses of all descendants including its own type. Any such positive sum has convex log because its second derivative is the current mass-weighted variance of the rates. The total mass has the same property. A single type has linear log mass. These facts apply on ordinary elapsed time after removing a common multiplier. They yield four checks.

1. If N is a leaf, log(p_N/p_Q) is concave. Use months 13, 61 and 86 since the first draw. Multiply the second difference with coefficients (25,−73,48) by 2.07. It contributes a nonpositive quantity to D for every feasible path.
2. If S and Q are disjoint, their VAFs sum to at most 1/2. Check all seven common draws.
3. For any proposed ancestor i of j, p_i≥p_j. Where their observed proportions reverse this order, the least possible joint D occurs at the pooled proportion by convexity. Other dates cost at least zero. Use the first seven draws for one ordered pair in the fixed priority list in [certify.py](certify.py).
4. Write J for markers whose parent is the unmarked background. Their carrier groups are mutually disjoint. The background share is 1−2Σ_{j∈J}p_j. The ratio

       Z = p_Q / (1/2−Σ_{j∈J}p_j)

   is Q mass divided by background mass. Log Z must be convex. This is the main test for the trees that survive the first three checks.

Enumerate every parent vector of length five with possible parents among the five markers and background, discarding cycles. This gives 1,296 trees. Classify them in the stated priority order. The first three checks cover 625, 309 and 335 respectively. For the other 27, S belongs to J and Q does not. When R belongs to J, R is a leaf. The program checks these properties in each tree. The nominal lower bounds range from 166.5588 to 317.669 across the nine reported branches. Within each tree, the support of the calculation is a fixed set of at most 15 reported observations.

### Log constraints

For a term c log p added to D, the unconstrained minimum over (0,1) occurs at p=(2y−c)/(2n−c) when c<2y. This follows by differentiation and also follows from convexity in log p. Enlarging the physical domain up to one is conservative. [certify.py](certify.py) evaluates this minimum with rational p and a downward bound on each log contribution.

If individual dates may shift by up to w months, each coefficient of the N-leaf second difference before scaling changes by at most 2w. For both N and Q use each signed coefficient's upper limit separately. Since log p≤0, the resulting lower bound is conservative.

### Affine constraints

For Σwᵢpᵢ ≥ 1/2, choose any λ≥0. For the reverse inequality choose λ≤0. Then adding λ(1−2Σwᵢpᵢ) cannot increase D on the feasible region. For each reported term, the tangent at any chosen q in (0,1) supplies the lower bound

    D(p) − 2λw p ≥ D(q) − gq + min(0,(g−2λw)/2),
    g = 2(nq−y)/(q(1−q)).

This minimizes the affine expression over p∈[0,1/2]. An unreported term known only to obey 0≤p≤U contributes at least min(0,−2λwU). Bisection in floating point merely proposes λ and q. Verification uses rational versions and rounded-down logs. Inactive constraints may receive the trivial zero bound. A floating-point misclassification of a constraint as inactive would only weaken the certificate.

To round down log(x) for a positive rational x, convert the numerator and denominator separately to exact decimals, divide with precision 32 and step down one representable value. Take the correctly rounded decimal natural logarithm and step down once more. Negative log coefficients are handled using reciprocals. Other certificate arithmetic uses fractions or integers. Completed nonnegative lower bounds are floored to multiples of 0.0001 before the final combinations.

### Covering all possible ratio levels

At any threshold r>0, the statement Z≥r is equivalent for positive background to

    Σ_{j∈J}p_j + p_Q/r ≥ 1/2.

The reverse holds for Z≤r. Thus the preceding affine bounds apply at each threshold. Use the geometric grid r_j=0.001(26/25)^j for j from 0 to 400. An endpoint in the bin ending at r_j pays at least the cost for Z≥r_{j−1}. The first bin extends down to zero with cost zero. Above the last bin, the endpoint alone pays the cost for Z≥r_400. Vanishing background is also covered by this last inequality, since Q is positive at the observed dates for finite D.

Use months 13, 38 and 73. For outer bins i and j, convexity gives a middle upper bound at grid index

    ceil((35 i + 25 j + 2w |i−j|)/60),

where w is the allowed independent date error in months. The interpolation weight is largest when the middle date moves later and both outer dates move earlier. Its smallest value comes from the opposite shifts. This gives exactly the nominal weight 25/60 plus or minus 2w/60. Taking the ceiling relaxes the upper constraint. Minimize the sum of the three costs over every outer-bin pair and the overflow cases. This covers the full continuum of ratios, including arbitrarily extreme rates. No discretization of possible true rates is imposed.

### When R is a top-level marker

The R VAF at month 73 is missing. In the remaining trees where it affects the denominator, R is a leaf, so log p_R is concave. Partition its unknown VAF using endpoints 0, 0.003, 0.009, 0.023, 0.040 and 0.5. Use the upper edge to relax the ratio calculation. Use the lower edge for a separate concavity bound using months 0, 25, 51, 61 and 73. Each adjacent secant difference is nonpositive. Combine these three differences with the fixed nonnegative multipliers in the code. Their net coefficient for the missing log VAF is nonnegative, so substituting the log lower edge decreases the objective. For lower edge zero, omit the concavity test. For the highest bin only the concavity test is needed.

This second test has four measured terms disjoint from the ratio test. Their lower bounds can therefore be added. If dates are uncertain, each positive gap h ranges within its nominal value ±2w months. Holding multipliers fixed, the infimum of D plus the log constraints is concave in the inverse gaps because it is an infimum of affine functions. Minimize over all 16 corners of the enlarged independent inverse-gap box. The two numerical tests may choose different worst dates. This relaxes the physical problem and keeps the lower bound valid.

For the limiting S,N,R root set at nominal dates, the bin from 0.003 to 0.009 pays at least 7.3332 in leaf constraints and 159.2256 in ratio constraints. The other bins cost more. The lower bound therefore reaches 166.5588 without assuming an unreported value of zero or any assay-specific detection cutoff.

## Conservative sampling bounds

The following is a mathematical sensitivity for a fixed choice of individual, assay targets, observation mask, times, depths and test statistics. The actual choice was retrospective. Let d(q,p) denote Bernoulli KL divergence, so D=2n d(y/n,p).

### One binomial count

For X∼Binomial(n,p), q=X/n and 0<λ<1, concavity of the binomial log likelihood in the proposed success probability implies

    E exp(λ n d(q,p)) ≤ Σ_{k=0}^n B_{k,n}((1−λ)p+λk/n),

where B_{k,n}(x)=choose(n,k) x^k(1−x)^(n−k). Indeed the likelihood at q to power λ times the likelihood at p to power 1−λ is at most the likelihood at their weighted average.

Expand each polynomial at x=(1−λ)p. The coefficient from its jth derivative after summing over k is

    (λ/n)^j / j!  ×  (d/dx)^j Σ_k k^j B_{k,n}(x).

The moment polynomial of a binomial has degree j with leading coefficient n(n−1)…(n−j+1). This follows by writing k^j in falling factorials. The whole bound is therefore Σ_{j=0}^n λ^j ∏_{a=0}^{j−1}(1−a/n), at most 1/(1−λ).

### Independent read blocks

Partition a count into independent blocks, each of at most B reads. Allow arbitrary within-block dependence with each read having marginal probability p. Put k=floor(n/B). The observed fraction is a weighted mean of independent [0,1] block averages with mean p and weights at most 1/k. Replacing each average by a Bernoulli(p) independently increases expectations of convex functions by the endpoint chord inequality.

A vector of nonnegative weights summing to one with maximum 1/k is a convex combination of weights uniform on k-element subsets. At a vertex of this polytope, two interior coordinates would permit a compensating perturbation and a single interior coordinate is incompatible with the required sum. Jensen's inequality thus bounds every convex expectation by that for a binomial fraction based on k independent Bernoulli draws. Apply this to exp(λ k d(q,p)), a convex function of q. The same 1/(1−λ) bound holds.

### Multiple calls and composite null

Suppose counts are independent across the assayed marker-date pairs, including those from the same person or draw. Let η be the smallest floor(n/B)/n over reported counts. For a fixed collection of at most m such counts, the probability of summed D at the true parameters exceeding d₀ is bounded by

    exp(−z + m + m log(z/m)),    z=η d₀/2 > m,

and by one otherwise. Multiply the moment bounds and minimize the Chernoff expression at λ=1−m/z. This handles independent small-cluster dependence only. A shared unknown probability shift across an entire sample would require another analysis.

For the first statistic minimize summed D over the null, using all 36 observations. For the second, each tree uses its own deterministic witness subset of at most 15 observations as assigned by the branch rules above. Minimize this subset D over parameters and trees. Under any specified true null, the appropriate statistic cannot exceed the sum at the true tree and parameters on its assigned set. Thus the same tail bound applies without multiplying by 1,296. The two statistics are distinct. The finite certificates give the same conservative lower thresholds for both. The smaller-set calibration is specific to the stated ordering of branches, marker roles and dates. It cannot retroactively account for their selection from the observed data.

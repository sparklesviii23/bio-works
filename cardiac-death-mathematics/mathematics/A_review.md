# Independent mathematical and semantic review · 27 December 2026

**Reviewer and independence.** The agent responsible for the Clinical modules reviewed the separate implementations in Frontier, Completion, Relabel, Mechanism, MechanismMoments, MechanismOverlap and MechanismPanel. This is cross-review by an AI agent, not external peer review. This report gives no independent certification of the Clinical modules. The scope was the V2 specification, finite-count proof notes, formal statements and definitions as available during the audit. Final typeset wording, raw ECG preprocessing and causal applicability require their own checks.

**Decision.** The bounded claims below are supported. The B9 lift from scalar scores to empirical groups was missing at first review. It now has an explicit proof. The main residual hazard is extending an existence statement for unspecified measurement errors to a conclusion about particular calibrated human recordings.

## Count and ranking checks

- **A8, Frontier.sharp and midpointOptimal.** Natural subtraction clips at zero. Thus when e exceeds a, the minimum recorded-positive count after flips stays zero. The upper endpoint clips at b flips in the opposite direction. Every intermediate integer is feasible by varying k first and flipping only on one side at a time. Both endpoint witnesses obey the single shared flip budget. The radius is for a real estimate of a count. An integer estimator would need a rounded-up radius for odd range width. The result remains valid at zero total as a count claim, but a share requires positive total. Verified by enumeration over 28,812 parameter combinations.
- **A10, Completion.sharp_completion and music_certificate.** Feasible extra counts have nonnegative known-label components and an unknown-label component with a *shared* upper budget. Monotonicity puts all available adverse events in a single stratum for either extreme. In particular no positive denominator is lost when the known count is positive. Enumeration gave 60 feasible allocations, 24 distinct shares and extrema 10/41 and 4/11 at 365 days. It gave 168 allocations, 50 shares and extrema 22/85 and 15/44 at 1,095 days. These are sharp extrema for finite completion, not a continuous identified set, sampling interval or a statement about another population. The actual MUSIC aggregate tables have no already-confirmed event with unknown LVEF at these cutoffs. If there were any, those events would need a *mandatory* contribution to the denominator. The two uncertain cases used here are censored with missing labels. The checksum-pinned public file returned by `scripts.music_recheck.fetch()` had no record exiting exactly at either cutoff, so a less-than versus less-than-or-equal censoring tie does not alter this example. The inference presumes correct cause and LVEF among known observations.
- **B9, Relabel.split_auc, relabel_bound, attained_groups.** Old and new pair sets split over disjoint sums. With change $-pu+(p-q)v+qw$, the sum of positive coefficients and magnitude of negative coefficients both equal $\max(p,q)$. Constant group scores in orders $B>C>A$ for $p\le q$ and $B>A>C$ otherwise attain the positive bound. The original `attainable` only exhibited three scalar comparisons. The added `mean_const` and `attained_groups` now lift the argument to arbitrary finite nonempty group sizes, closing the gap for a sharp **absolute** shift. A separate negative attainment theorem is unnecessary for that statement. Reversing the order in these witnesses attains the negative in ordinary arithmetic. Enumerated 5,832 group-size and tied/untied constant score configurations. The bound assumes the same scores before and after the one-way reassignment. Retraining would invalidate it.

## Observation-law checks

- **B1–B4, Mechanism.** A finite lottery defines a positive normalized linear functional on all real probes. Indicators recover all point masses, so equality of those functionals really is equality of laws. The unrestricted scalar counterexample has no sign/box restrictions. The normalized array example does, but requires identical columns of the lead-time operator. The mixture draws a class once for the whole trace. The same noise lottery and the same conditional trace give equal laws, even with correlated entries. With unequal deterministic signals the strict second-moment gap is $w(1-w)(a-b)^2$ at interior weights. Equality of means alone would fail. No assumption here is a general biophysical law about ECG leads.
- **B5–B6 and U1, Mechanism.** The rank condition is a kernel test modulo the nuisance image on unrestricted coordinates. The difference hypotheses hold for additive maps. A fixed affine offset cancels outside these maps. Arbitrary constrained domains need a feasible-contrast version. The two-probe noise bound reaches its maximum with opposite-signed errors, without clipping recovered values. The fold example has identical squared values across the two signs and distinguishes same-sign nonzero inputs. The causal witness overwrites a binary exposure and leaves its exogenous source unchanged. Its observational equality and postintervention disparity are coherent. The error bound uses the triangle inequality at a common observation or common distribution. The target must vary on the fiber to get a positive obstruction.
- **B7, MechanismMoments.sharp_moments, sharp_repeats, sharp_sensitivity.** For $D$ in $[0,1]$, mean $m$, $g=E[D(1-D)]$, reflection permits $t=\min(m,1-m)$. The inequality $2aD-D^2\le a^2 1_{0<D<1}$ holds for $a\le1/2$, including both endpoints. At $a=1/2$ it yields $4g$ and at $a=(t-g)/t<1/2$ it yields $t^2/(t-g)$. The second branch requires $2g>t$ and has positive denominator by feasibility. For $g=0$ the coexistence mass must vanish. For $g>0$ the two interior support points used for the upper witness are valid even at zero variance, where one mixing weight can vanish. Convex mixing fills the interval. The paired-reading cross moment is the true joint moment **minus** conditional cross error averaged over people. The projection in `sharp_repeats` is exact for two moments with unrestricted real readings and a covariance cap. It does not characterize fit to a specified complete observed law. Checked 462 rational finite distributions including degenerate ones.
- **B8, MechanismOverlap.full_overlap_iff and no_uniform_test.** For independent draws X and Y from competing laws with the same mean m, and fair sign S, the two readings can jointly equal $(X+Y-m+S,X+Y-m-kS)$, where k is the average of their variances. Considering X or Y as the latent state gives centered independent-of-own-state errors with conditional cross products differing in sign and magnitude half the variance difference. This constructs a common full observed law. Conversely common first and cross moments force the means and the covariance-gap restriction. The two errors within each pair need not be independent. Their distributions may differ across explanations. Equality for one person propagates to any finite product of independent people via the recursion in `batch`. The worst-case testing result quantifies over unknown error laws, not an already known measurement model. For a meaningful pure-versus-coupled distinction take the mixing weight strictly interior. Checked 5,612 equal-mean pairs of finite laws by comparing entire pair histograms and exact covariance residuals.
- **B10, MechanismPanel.panel_iff and panel_certificate.** Put $v=w(1-w)$, and let A be the weighted within-class covariance matrix. The alternative constant-share explanation must absorb $v$ in every entry. The off-diagonal constraints require $v\le2\rho$. Each diagonal of A is at most $V-v$ and each off-diagonal is at most $\rho-v$. Nonnegative diagonal entries and nonnegative variance of the coordinate sum force $V\ge v+(n-1)\max(0,v-\rho)$. Conversely set $a=\max(0,v-\rho)$ and take one uniform coordinate K, adding $\sqrt a(n1_{K=i}-1)$ to each component i of the class mean. The within-class diagonal is $(n-1)a$ and the off-diagonal is $-a$. The *same mixed outcome law* satisfies the constant-share caps, giving distributional attainment. Checked 147 configurations of the tight simplex construction. With $w=1/2,V=3/8,\rho=1/8$, the required V is $3/8$ at two repeats and $1/2$ at three. This is an existence boundary under real-valued readings and specified conditional caps. There is no common upper bound on stochastic error implied by actual human measurements here.

**Scope of audit.** Ran `lake env lean --stdin` importing Frontier, Completion, Relabel and MechanismPanel. The transitive axiom lists from `#print axioms` on Frontier.sharp and midpointOptimal, Relabel.mean_const, attained_groups and relabel_bound, Completion.sharp_completion and music_certificate, Mech.sharp_repeats, sharp_sensitivity, full_overlap_iff, no_uniform_test, panel_iff and panel_certificate each contained exactly `propext`, `Classical.choice`, `Quot.sound`. This check used built objects. The clean umbrella audit remains the authoritative dependency check.

## Independent finite arithmetic checks

Run the following with Python 3. It uses no patient records. These small-domain checks seek implementation errors. General claims rely on the proofs.

```python
from itertools import product, combinations_with_replacement
from fractions import Fraction as F
from collections import Counter, defaultdict

n8 = 0
for a,b,m,e in product(range(7),repeat=4):
    for l in range(m+1):
        for h in range(l,m+1):
            xs={a-i+j+k for i in range(a+1) for j in range(b+1)
                if i+j<=e for k in range(l,h+1)}
            L,U=max(0,a-e)+l,a+min(e,b)+h
            assert xs==set(range(L,U+1))
            assert (2*L>a+b+m)==all(2*x>a+b+m for x in xs)
            assert (2*U<=a+b+m)==all(2*x<=a+b+m for x in xs)
            assert min(max(abs(z-2*x) for x in xs) for z in range(2*(a+b+m)+1))==U-L
            n8+=1
print("A8",n8)

def auc(x,y):
    return sum(2*(a>b)+(a==b) for a,b in product(x,y))*F(1,2*len(x)*len(y))
n9=0
for a,b,c in product(range(1,7),repeat=3):
    p,q=F(b,b+c),F(b,a+b)
    for x,y,z in product(range(3),repeat=3):
        A,B,C=[x]*a,[y]*b,[z]*c
        delta=auc(A+B,C)-auc(A,B+C)
        u,v,w=auc(A,B),auc(A,C),auc(B,C)
        assert delta==q*(w-v)+p*(v-u)
        assert abs(delta)<=max(p,q)
        if (x,y,z)==((0,2,1) if p<=q else (1,2,0)):
            assert delta==max(p,q)
            assert auc([-i for i in A+B],[-i for i in C])-auc([-i for i in A],[-i for i in B+C])==-max(p,q)
        n9+=1
print("B9",n9)

for a,b,p,q,u in [(10,28,4,1,2),(22,58,6,3,2)]:
    vals=[F(a+i+k,a+i+k+b+j+l) for i in range(p+1) for j in range(q+1)
          for k in range(u+1) for l in range(u+1-k)]
    assert (min(vals),max(vals))==(F(a,a+b+q+u),F(a+p+u,a+b+p+u))
    print("A10",len(vals),len(set(vals)),min(vals),max(vals))

groups=defaultdict(list)
n7=0
for p in combinations_with_replacement([F(i,6) for i in range(7)],5):
    m=sum(p)/len(p)
    g=sum(x*(1-x) for x in p)/len(p)
    t=min(m,1-m)
    c=F(sum(0<x<1 for x in p),len(p))
    low=4*g if 2*g<=t else t*t/(t-g)
    assert low<=c<=int(g>0)
    groups[m].append((p,g))
    n7+=1
print("B7",n7)

def empirical(p,q,m,k):
    # Return the entire joint probability histogram in common integer-mass units.
    return Counter((x+(z-m+s),x+(z-m-s*k)) for x,z,s in product(p,q,[-1,1]))
def noise(p,m,k):
    errors=[(x-m+s,x-m-s*k) for x,s in product(p,[-1,1])]
    assert sum(a for a,b in errors)==sum(b for a,b in errors)==0
    return sum(a*b for a,b in errors)/len(errors)
n=0
for m,ps in groups.items():
    for (p,g),(q,h) in combinations_with_replacement(ps,2):
        k=m*(1-m)-(g+h)/2
        assert empirical(p,q,m,k)==empirical(q,p,m,k)
        assert abs(noise(p,m,k))==abs(noise(q,m,k))==abs(g-h)/2
        n+=1
print("B8",n)

n10=0
for n,w,s in product(range(2,9),[F(i,8) for i in range(9)],[F(0),F(1,8),F(1,4)]):
    # Choose feasible off-diagonal penalty a=s^2 and hit the variance boundary.
    a,v=s*s,w*(1-w)
    if 2*a>v: continue
    rho,V=v-a,v+(n-1)*a
    vecs=[[s*(n*(k==i)-1) for i in range(n)] for k in range(n)]
    for i,j in product(range(n),repeat=2):
        c=sum(x[i]*x[j] for x in vecs)/n
        assert c==((n-1)*a if i==j else -a)
        pooled=sum(w*(1+x[i]-w)*(1+x[j]-w)+(1-w)*(x[i]-w)*(x[j]-w)
                   for x in vecs)/n
        assert pooled==(V if i==j else rho)
    n10+=1
print("B10",n10)
```

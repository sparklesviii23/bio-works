# Questions left by the zero-threshold analysis

**Sole author — Pomirleanu Vlad-Andrei**

These questions concern the locked shift unless noted. They distinguish a sufficient condition from an established property. The notation is defined in [the theorem insert](LATEX_THEOREMS_DROPIN_R14.tex).

## 1. Location of the maximizing means

**[CONJECTURE]** Some ergodic entropy maximizer has $2/5\le\mu(\mathrm{GC})\le3/5$.

The full conditional law is established, including after conditioning on the entire two-sided exterior. The unresolved quantitative part in (17) is to place the expected unmatched signed blocking count for at least one such law in $[-2/5,2/5]$. The example in “A phase transition in the general class” shows why a general entropy gap and even the full conditional law cannot imply this solely from the coarse hypotheses (1) and (2). The periodic witnesses for the actual model rule out an inference from the two scalar equations.

A law strictly inside the band gives the ordinary filtered entropy limit. At an endpoint the existing recurrence implication gives the limsup. The ordinary limit follows in addition if some block admits legal changes of its GC count with positive probability, if the law can reach the marker from even one direction, or if the same mean is reached at full pressure with the two ends of (18). The finite-type alternative also gives the ordinary conclusion. The remaining endpoint case requires both alternating pairs to have maximum five, six or seven and neither direction to have access. The ordinary limit, the limsup equality and the requested existence of a single ergodic law are distinct assertions. Differentiability of $P$ at zero also remains separate.

## 2. Completeness of effective lower approximations

**[CONJECTURE]** The unrestricted zero-tilt pressure can be computed to arbitrary precision.

Known sufficient conditions include each of the following.

- Full pressure of the finite words having the two prescribed ends, equivalently $p_*(0)=P(0)$. A maximizing law seeing $W$ suffices. So does success of (19) for either pair of alternating alphabets. A finite-type subshift carrying an entropy maximizer, with a verifiable bound on all possible arms, is another sufficient condition.
- The aggregate comparison (13) with effective constants and an effective cutoff. Its loss can be exponential in the arm length at a sufficiently small exponent. A positive pointwise probability of filling every one-site hole is false.
- The common endpoint roots in (21) having gaps arbitrarily close below the top growth factor, as in (23a). The final example shows how an entire interval can arise in a related class even with bounded lists.
- A minimal dynamical subsystem of a maximizing support having a word with no opposite in that support. This gives another finite-type lower search without using the special marker.

The missing step is to show that some lower procedure reaches the full value, or to bound the omitted pressure by another effective argument. A converging computable sequence of upper bounds by itself does not establish a computable rate.

## 3. Necessary structure of a difficult maximizing law

Suppose the finite-type and marked lower searches fail together. For each of the pairs AC/GT and CT/AG the analysis in the alternating-word section leaves only these options for an ergodic maximizing law.

- The joint maximum alternating length is five, six or seven.
- Both lengths are unbounded, the direction with access is unique, and in an interval of a fixed multiple of the corresponding $2^{\kappa m}$ scale both orientations occur at length $m$ with probability tending to one. The support must then distinguish specific words from their opposite words.

In the second case there is a further terminal law with exact growth, in the chosen orientation, from which the marker is almost surely inaccessible. Its finite suffixes have logarithmically growing minimum lengths of completions to the marker as in (23d). A stationary law and a terminal law may have different distributions. A statement proved under just one of these laws cannot be transferred to the other without proof.

## 4. Questions beyond the two specific targets

The exact status of uniqueness of the maximizing law, summability of unbounded witness counts at an actual maximizing law and existence of a uniform positive density of free score-changing intervals are open in this analysis. The known sharp alternating gluing example supplies a necessary edit scale on one pair of words. Sufficiency at that scale for all extendible words is a separate problem.


## 5. Periodic approximation

Do the legal period words have full upper growth, even with no restrictions at their endpoints? Under the established entropy gap this is equivalent to exhaustion by finite-type subsystems and suffices for computability. The corresponding question with the whole-period GC filter added would imply the ordinary unrestricted filtered limit if the rate is $P$. The proofs do not establish that either class of periods has this rate. In (23e) one needs control of the rarer marginal probability itself. A bound on simultaneous opposing occurrences alone does not give this control.

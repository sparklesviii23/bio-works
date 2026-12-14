# Round 14 results and dependency map

**Sole author — Pomirleanu Vlad-Andrei**

All SantaLucia statements use threshold zero. Symbols and proofs are in [the theorem insert](LATEX_THEOREMS_DROPIN_R14.tex). The proof numbers below are local to this round. For inputs, replay scope and audit checks see [verification](VERIFICATION.md).

## Local variation at full pressure

- **[EXACT THEOREM] Equilibrium laws on finite sets.** In the pair-exclusion class (1), every ergodic equilibrium above the entropy threshold (2) samples every feasible finite refill given its actual exterior, with probability proportional to the tilt weight. Bilateral conditional entropy per site tends to the entire entropy rate. At zero tilt the normalized log number of refills converges in mean to that rate. The conclusion applies to every ergodic entropy maximizer in the locked model.
- **[EXACT THEOREM] Legal substitutions.** Length-preserving replacements have an exact change-of-measure law. Under eventual gap monotonicity, length increases have the one-sided comparison (4). One positive-mass increase suffices for the two-way factor (9b) with a common constant. The factor equals the full pressure at zero for maximizing laws seeing the marker.
- **[EXACT THEOREM] Composition response.** Equations (8) and (9) reduce the mean to accessible letter counts. Equations (16) and (17) cancel mutually blocked attempts by transport. If a legal block change with nonzero score difference has positive probability then the variance on long intervals grows at least linearly. One may change the mean in either direction with at most quadratic entropy cost locally at zero tilt. At a GC endpoint the same feasibility condition gives the ordinary filtered limit.

**Dependencies.** Variational principle and two-sided averaging → past-selected lists (Lemma 1) → edited arms (Lemma 2) → simultaneous substitutions (Lemma 3) → counting inverse images in (4) → finite conditional law. The block entropy result uses Lemma 2 plus the arithmetic marking and label argument of Lemma 4. The response in (9a) hides all selected intervals before testing freedom. The reverse law (9b) uses finiteness of critical crossings and an average over two separated changes. The final identification of its factor additionally uses (18) and the trimming argument of (19a). The two-ended pressure proof does not use (9b).

## Infinite-range words with a chosen marker

- **[EXACT THEOREM] Lengthening.** In the locked shift, $W=\mathtt{CCACCCACCCACCCACC}$ can be extended in its period by any multiple of four. A segment with disjoint copies at both ends can be replaced by such a fragment at least two letters longer than the old segment. This includes checks on arms reaching into an old flank.
- **[EXACT THEOREM] Equation (18).** For every tilt, legal words beginning and ending with $W$ have an ordinary pressure limit $p_*(t)$ equal to the supremum over effectively enumerable finite families whose arbitrary concatenations work. A sparse set of forward scans and all backward scans are matched by biased independent binary labels. Separating intervals carry entropy supplied by any earlier family. The proof uses the same fixed spacing factor on both sides of the comparison.
- **[EXACT THEOREM] Equation (19a).** The closure of attainable mean and entropy pairs for these families is compact and convex. The ordinary filtered limit with those ends equals its constrained maximum and the minimum of the tilted dual formed using $p_*$. The top face contains every mean attained by a full-rate sequence of words with the two ends.
- **[EXACT BOUND] Equation (19b).** For this two-ended GC-filtered limit the old exponential lower factor $3.39349964$ still applies. The proof uses the earlier live-path certificate, a static check of its orientation table and a backward count of successively blocked exits. It adds a structural property to the old bound.
- **[CONDITIONAL THEOREM] Full pressure.** An ergodic maximizing law seeing $W$ suffices for computability of $P(0)$. More generally the equality $p_*(0)=P(0)$ suffices. Separate positive-probability access at left and right cuts suffices for the law to see $W$. The finite-alternation alternative and the two return tests give other sufficient conditions. If the closed band intersects a convex hull of full-pressure means reached with the two ends, the ordinary unrestricted filtered limit equals $P(0)$.

**Dependencies.** The integer loop law, four periodic phases and the G-triple restriction give the lengthening operation. Lengthening plus the biased scans and guard construction imply (18) independently of the equilibrium arguments. Independent families and convexity give (19a). Static orientation facts, earlier growth and earlier tilted upper estimates yield (19b). Lemma 2 and (4) are needed to infer positive marker mass from separate access. The return test uses that one direction is accessible and a finite-word extension, with its time cost included.

## Erasures, endpoints and obstruction results

- **[EXACT THEOREM] Equation (12).** In the class with lists on both sides of growth strictly below the growth of a freely concatenable family, the central $m$ letters of an arbitrary interval of length $m+2r$ have exponentially many fillings, leaving two fixed-width end intervals vacant. This holds against every legal exterior. In the locked model the factor may be $3.35$ with a fixed prefactor.
- **[CONDITIONAL THEOREM] Equation (14).** A single aggregate ratio on the two end intervals, (13), gives a computable pressure-error function with explicit geometric sum. **[EXACT THEOREM]** This works unconditionally with a positive activity for a missing-site symbol, an auxiliary alphabet.
- **[EXACT THEOREM] Equations (21)–(23).** A nonstationary law at the end of a word has exact continuation identities and exponential tails for overlooked terminal tests. The largest common root of two endpoint equations is the full growth factor. The common roots admit decreasing finite outer enclosures. A unique common root above the prior lower bound would give a computable rate.
- **[EXACT THEOREM] Stationary approximation.** Near-maximizing stationary laws of longer span systems have stable finite replacement menus in the limit. The limit statement requires no estimate for unbounded witness counts.
- **[EXACT THEOREM] Worst-case joining.** For the specified two opposite alternating halves the necessary bridge length is exponential with sharp log slope. With a linear allowance of intervening letters the optimal number of substitutions is asymptotic to $\kappa n/\log_2 n$. These halves occur in full periodic points.
- **[EXACT THEOREM] A different system.** The section “A phase transition in the general class” gives a four-symbol, nonregular example in the general class with dead ends, the conditional law, and a genuine difference between constrained entropy and its pressure dual. It has no bearing on the existence of a corner for the locked rules without an additional argument.

**Dependencies.** The stack moment column, the original finite lower language and first-failure induction give (12). Summation by arm length gives (14) only after (13). A weighted generating series and the same list bound give the endpoint law independently of (13). The stationary assertion uses disjoint coverage, entropy splitting and limits. See the [failure ledger](DISPROVED_APPROACHES.md) for precise restrictions on interpreting the examples.


## Small factors in the support

- **[EXACT THEOREM]** Every ergodic entropy maximizer has positive probability on every two-letter word and at least 54 of the 64 triples. The 48 common triples are listed in the theorem insert. In any direction from which the marker is inaccessible, four specific further triples and at least two more occur. Seeing the marker gives all 64. Every such law assigns positive mass to seven consecutive AT letters, with no specified order.
- **[EXACT THEOREM]** If the two-ended pressure is strictly smaller than full pressure and an alternating length is unbounded, (19c) forces polynomial growth of the running maximum of normalized finite counts. Its lower exponent is $P/\kappa-1$ for the pair in question.

**Dependencies.** One-sided access and the exact loop comparisons give the missing-word trials. In the repeated-triple test a trial remains safe from long arms only while the opposite stays absent. The list intersection test and the backward reader prove that all choices cannot be stopped by one past. The twelve-type argument uses successive elimination of maximal AT run types and a strict bound on the number of predecessor segments. The polynomial obstruction uses the return test, disjoint locations and the finite entropy chain rule.


- **[EXACT THEOREM] Uniform abundance.** On the entire maximizing face and on nearby high-entropy span laws the forced pairs, 48 common triples and at least 54 triples in total have frequencies bounded away from zero. The same holds for the event of seven AT letters. In finite words the exceptional sublanguage has exponentially smaller growth. The constants are existential.

**Dependencies.** Use a fixed test for each union of eleven triples, minimize it on the compact maximizing face, then apply translation averaging to a hypothetical exception family of full growth.


## Further reductions for effective pressure

- **[EXACT THEOREM]** If a minimal subsystem of a maximizing support contains any word whose opposite is absent in that support, the finite-type lower search reaches full entropy. The proof takes two occurrences of the same sufficiently long block, makes a legal periodic word and uses its long overlapping copy as an expandable word. If this search fails, every such minimal subsystem lies in the intersection of the support with its reversed complement. In an asymmetric support minimal under retaining full entropy this intersection has strictly smaller entropy.
- **[EXACT THEOREM]** (23a) uses the connected component of the common endpoint enclosures containing the upper finite growth. Interpolating the new pair tests with their actual weights puts the entire segment from full to relaxed growth inside the finite enclosure. A failure to reach the true value from below requires an interval of exact common roots ending there. Isolated lower roots cause no problem.
- **[EXACT THEOREM]** (23b)–(23d) give logarithmic necessary growth of the shortest appendage on long suffixes of an inaccessible terminal history. If a prefix-closed family has sufficiently short appendages throughout, its expected number of legal continuations against that terminal law has exponential growth at most the list exponent. For the stationary assertion only the almost-sure logarithmic obstruction is used.

**Dependencies.** The periodic word uses (10). The root component uses finite monotone interpolation and (21)–(23). The short-completion bound uses the endpoint extension identity to count arms straddling a cut. It also uses earlier prefix counts to control arms entirely inside the attempted continuation. The stationary comparison uses Lemma 2 in place of (21).


## An explicit limit to the general theory

- **[EXACT THEOREM]** Equations (24)–(26) describe a computable four-letter system with arbitrarily long dead ends and noncomputable pressure above $\log_2(7/2)$. Every gap set is empty or an initial integer interval beginning at three. There are at most three arm candidates at each length per direction. The unfiltered and 40–60% GC-filtered limits agree. All finite-type subsystems have zero entropy and at the entropy maximum no finite substitution changes length or GC count.
- **[EXACT THEOREM]** Every growth factor in $(1,2^P]$ solves both terminal equations for this example, including in its version without any halting events. This rules out spectral isolation from the one-sided list condition alone.

**Dependencies.** A diagonal argument gives the noncomputable sum. The two short loop costs enforce membership of each slot height in a computable sequence. The two remaining tests impose alternation at successive levels. Exact data counts and the limiting frequency of each level give the common pressure formula. Shifting all sufficiently late heights and passing terminal equations to the limit gives the interval of roots.

**Scope.** The example uses the same four letters and every retained pair is negative under the original convention. It adds finite local syntax and omits most negative pairs. The argument does not prove noncomputability, rigidity or an interval of roots in the locked model.


## One-sided composition interpolation

**[EXACT THEOREM]** Equation (19d) permits an ergodic input with access to the marker in either direction to contribute any proportion of the word. The remaining proportion can come from any family point in (19a). The inequality holds for the ordinary lower limit, including endpoint means. If an ergodic maximizing law in the GC band fails to give the ordinary limit, it must therefore be at an endpoint, admit no nonzero GC changes at fixed length, have neither direction of access and have joint maximum five, six or seven in each of the two alternating pairs.

**Dependencies.** Use the surprise estimate of Lemma 1, one available end, the fixed guard of (18), families of interior mean and bounded length trimming. The finite-type alternative uses the balanced edge law, an entropy perturbation on missing edges and the decomposition of paths into cycles.


## Closing periodic words

- **[EXACT THEOREM]** Under (1) and the strict gap at zero tilt, full upper growth of period words, exhaustion of topological entropy by finite-type subsystems and exhaustion by the special finite graphs $Y(m,D)$ are equivalent. Here $D\cap D^*=\varnothing$. A prescribed subcollection of periods of full rate contains families of arbitrarily close rate admitting independent concatenation. If those periods meet the GC band, rotation and truncation give the full ordinary filtered rate. Ergodicity of a limiting measure does not follow.
- **[CONDITIONAL THEOREM]** Summability of the probabilities of the rarer orientation with suitable span weights suffices for free families at the entropy rate of an ergodic law. With an unpaired positive-probability word, equation (23e) uses the score of the individual word. Positive probability of suitable clean cuts suffices too. No summability condition has been established at a maximizing law in the locked model.

**Dependencies.** Use the finite coverage estimate in either order and on self-opposite overlaps, then count rotations realizing each marked position. The threshold scan on the circle requires three possible label values, one for occurrences of both signs. The collars handle small spans, and the common frozen signs fix both complete arms for every remaining possible violation. The converse uses closed paths in finite graphs. The sufficient cut tests use ergodic averaging and conditional surprise independently of that scan.

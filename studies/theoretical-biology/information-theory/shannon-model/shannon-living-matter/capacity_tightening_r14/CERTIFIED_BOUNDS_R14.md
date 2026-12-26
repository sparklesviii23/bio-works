# Conditional entropy and prescribed ends for distant exclusions

**Sole author — Pomirleanu Vlad-Andrei**

**Round 14 • Locked threshold zero**

## Main result

**[EXACT THEOREM]** Every ergodic entropy maximizer of the locked two-sided shift is conditionally uniform on **all** legal replacements of a finite interval given its entire exterior. Moreover, if $L_m$ is the number of such replacements of $m$ consecutive letters, then
$$
      m^{-1}\log_2 L_m\ \longrightarrow\ P(0)
            \quad\text{in }L^1.
$$
Thus a typical exterior admits exponentially many refills at the full entropy rate. This conclusion needs no a priori extension property. A word with one unfillable site, even between two periodic tails, exists in this very system.

The general result covers a finite alphabet with involution, finite local exclusions and oppositely matched arms whose interaction distance is bounded by an exponential of a symmetric additive edge score times a polynomial. A sufficient condition is an entropy rate above the larger of the palindrome and opposing-list exponents, as specified in (1)–(2) of the [proof](LATEX_THEOREMS_DROPIN_R14.tex). The proof protects sparse simultaneous changes by marking near matches. To change whole blocks it uses sparse aligned subwords, shared orientation labels and random labels on unused choices. The information spent per site tends to zero. The entropy threshold is certified for the locked shift using the earlier lower growth factor and an integer column comparison at $3.30$.

**[EXACT THEOREM]** A second mechanism gives a pressure formula for the actual infinite-range tests with a prescribed word at each end. Write $W=\mathtt{CCACCCACCCACCCACC}$. Let $p_*(t)$ be the supremum of tilted pressures over the finite freely concatenable families of (18). The pressure of words beginning and ending with $W$ has an ordinary limit equal to $p_*(t)$ at every tilt. Sparse positive and dense negative scans of the same words share biased labels. The long intervening segments can carry entropy themselves. With these two prescribed ends the ordinary GC-filtered limit $C_W$ exists and satisfies
$$
 C_W=\min_{t\in\mathbb R}
    [p_*(t)-\min(2t/5,3t/5)].
$$
This formula is for the prescribed ends only. Its lower bound below uses the unchanged earlier path language. Its supremum gives an effective **lower** search. Proving that this search reaches full pressure would require a further step.

**[EXACT THEOREM]** Full exponential growth of legal periodic words is equivalent, under the same entropy gap, to exhaustion of pressure by finite graphs inside the system. The graphs may require every window of a chosen length to use only an allowed list disjoint from its reverse complements. The proof freezes the rare positions where opposite scans coincide on a circle. The rest of the period can vary independently across concatenations. If the periods meeting the GC band have full upper growth, the unrestricted filtered counts have ordinary rate $P(0)$. Whether these periodic counts attain full growth here remains open.

**[EXACT THEOREM]** The general class admits noncomputable entropy even above the conditional-entropy threshold, with downward-closed nonempty gap intervals starting at three and at most three candidate arms of each length per direction. The construction in (24)–(26) uses four letters, the run and quadruplex tests, and an ordinary GC-filtered limit equal to the full rate. It enforces extra local syntax and retains just selected negative pairs. It shows why the general conditions cannot supply an effective modulus for all such systems. It gives no evidence that the locked pressure itself is noncomputable.

## Bounds and remaining gap

Use $A_n$ for all finite words before the whole-word GC filter and $N_n$ for the number passing it. Set $P=P(0)$, $D=\inf_t[P(t)-\min(2t/5,3t/5)]$, and let $\lambda_*$ denote the limit of finite-span growth factors.

**[EXACT BOUND]** Equations (18)–(19b), the elementary tilt bound, the unfiltered variational principle and the earlier Round 6 comparison give
$$
 1.76277386 < \log_2(3.39349964)
 \le C_W \le \liminf_n n^{-1}\log_2 N_n
 \le C(0) \le D \le P = \log_2\lambda_*
 \le \log_2(3.857436) < 1.94764223 .
$$
Also $C_W\le p_*(0)\le P$. The earlier finite bound $N_n\ge 3.39349964^n/2$ for $n\ge6655$ concerns unrestricted ends. No corresponding finite-length constant is claimed here for $W$. The existing enclosure $0.2556<P'_-(0)\le P'_+(0)<0.6811$ remains the numerical enclosure for maximizing GC means. These numerical facts come from Rounds 6, 9 and 12. No transfer search or numerical adjustment is involved in this round.

**[CONJECTURE]** Some ergodic entropy maximizer of the locked system has GC mean in $[2/5,3/5]$. This would give $C(0)=D=P$. A maximizing mixture in the interval gives the pressure equality $D=P$ but does not by itself establish the counting equality. Neither a proof of the conjecture nor a phase separation for the locked system is supplied here.

**[CONDITIONAL THEOREM]** An interior ergodic maximizing mean suffices for the ordinary filtered limit. At an endpoint, a feasible block change of nonzero GC difference with positive probability also suffices. So does one direction of access to the marker by (19d). For the prescribed ends, an intersection of the maximizing segment of (19a) with the interval suffices if $p_*(0)=P$.

**[CONDITIONAL THEOREM]** If $p_*(0)=P$, let $l_S$ be increasing certified lower approximations obtained by enumerating those families, and let $u_S$ be upper approximations to the finite-span pressures $P_S$ with error at most $1/S$. Then $0\le P_S-P\le u_S-l_S\to0$. A maximizing ergodic law seeing $W$ suffices. A second criterion is an unpaired word in a minimal subsystem of a maximizing support. Other sufficient tests concern alternating words, an aggregate ratio for two short vacant intervals, or gaps in the common endpoint roots arbitrarily close below the true growth. None of their outstanding hypotheses is assumed in the bounds above. The unrestricted vanishing error is open here.

## What the proof rules out

- **[EXACT THEOREM]** At least 54 distinct triples occur with positive frequency in each maximizing law, including a common set of 48. All pairs and some seven-letter pure AT word occur. The joint conclusions have uniform positive thresholds and an exponential gap for exceptional finite words. The thresholds are existential.
- **[EXACT THEOREM]** The actual opposing arms can be excluded against an arbitrary partial legal exterior while filling a long central interval in at least a constant times $3.35^m$ ways, provided a fixed width is left blank at each end. Equation (13) states the additional aggregate comparison needed for this route.
- **[DISPROVED]** Universal one-site repair, uniformly short joins of all extendible words, a finite first moment based solely on a high entropy rate, composition bounds based solely on the two averaged menu identities, and a specific product-measure event-graph criterion all have explicit obstructions. They have different hypotheses. In particular none disproves the GC conjecture.
- **[EXACT THEOREM]** In a separate infinite-range system with four letters and dead ends, the entropy threshold for the conditional law holds and the GC dual has a strict gap. The local rules of this example differ from SantaLucia.

## Audit trail

The [proof insert](LATEX_THEOREMS_DROPIN_R14.tex) contains the arguments and hypotheses. The [result map](PROVED.md) identifies their dependencies. [Verification](VERIFICATION.md) distinguishes exact finite checks from mathematical proofs. See the [failure ledger](DISPROVED_APPROACHES.md), [open problems](OPEN_PROBLEMS.md), [next attacks](NEXT_ATTACKS.md), [research record](RESEARCH_LOG.md) and [literature notes](LITERATURE_AND_METHODS.md) for the scope of the research. The pinned inputs and all certificates are local. Earlier files, the model and manuscript remain unchanged.

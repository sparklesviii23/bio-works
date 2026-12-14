# Failed implications and their witnesses

**Sole author — Pomirleanu Vlad-Andrei**

Each entry states the scope of the obstruction. The examples, reductions to finite checks and the proofs appear in the [theorem insert](LATEX_THEOREMS_DROPIN_R14.tex) unless an earlier round is specified.

| Status | Proposed inference | Decisive check |
|---|---|---|
| [DISPROVED] | Every locally legal finite history has a legal next letter. | The Round 12 word of length 37 has four failing continuations. Round 11's partition-function comparison is aggregate. This counterexample alone does not disprove it. |
| [DISPROVED] | A legal two-sided partial configuration with one blank always admits a refill. | The periodic halves with periods `ACTGCTTCACAG` and `GGTCTCACACCT` admit no letter between them. The string `AC` works as a bridge. |
| [DISPROVED] | Decreasing the energy magnitude of a stack cannot make a new forbidden pair. | In `GCGAAACGT` changing the first letter to A creates a match. The converse universal flip fails as well. |
| [DISPROVED] | The averaged letter identities (8) and (9), even separated by menu size, force a mean in the band. | Periodic examples have means $7/18$ and $23/38$. They do not have the full conditional law. |
| [DISPROVED] | An entropy rate above the list exponent and a mean in the band imply a finite expected number of witnesses at one site. | The guarded renewal construction gives an ergodic law with $2^h>3.39$, finite count almost surely and infinite expectation. Its construction gives no conclusion about an entropy maximizer itself. |
| [DISPROVED] | An independent product of equally likely letters passes the graph-only local lemma for the atomic negative pairs. | The finite rational adjacency test on lengths 3 through 6 already contradicts the singleton inequalities. The hypothetical law for all-subset positivity would have negative variance. This leaves dependent sources, grouping and use of actual joint probabilities open. |
| [DISPROVED] | A bounded or even subexponential gap always suffices for unchanged words in the recurrent support of some invariant law. | Opposite alternating periodic points require an exponential gap. With linear gap, $o(n/\log n)$ total substitutions in the halves are insufficient. This does not imply the same cost on typical maximizing samples. |
| [DISPROVED] | For every finite alternating maximum, continuation can fail only through an opposing word of that same length in the other phase. | Four-letter opponents at a short initial gap block the continuation of lengths five through seven. The statement proved for lengths at least eight accounts for the gap separately. |
| [DISPROVED] | Increasing the loop length by two always preserves legality of unchanged arms whenever the earlier loop cost was larger. | The loop table falls from 350 at length 3 to 330 at length 5. The proof checks this exception. One-step monotonicity also fails at lengths 14 and 30. |
| [DISPROVED] | Entropy separation from one-sided lists plus the Gibbs conditional law guarantees filtered equality for every model in (1). | The independent four-letter construction has two equal maximal outer pressures and a zero-entropy eligible component. Its full maximizing mixture has mean one half. This example changes the model and does not disprove the SantaLucia conjecture. |

## Other pitfalls

- The marker `CCACCCACCCACCCACC` belongs to a periodic legal sequence. That fact gives no lower bound for its probability in an arbitrary maximizing measure.
- Given a legal sample and an erased interval, many legal refills in a typical exterior do not supply a lower bound against all partial exteriors. The central filling theorem leaves two fixed-width intervals vacant.
- Holding a positive activity for a missing-site symbol gives an effective comparison. The constant diverges as that activity decreases to zero.
- A proof relying on pressure loss being globally nondecreasing with the GC tilt would conflict with the Round 13 calculation at span 12. The local sign at zero is still a different question.
- Sparse resampling of legal menus at a zero-tilt maximizer is initially uniform. Biasing those same menus has zero first derivative of the entropy cost. An entropy gain would require a genuine new inequality on the law or a different construction.


## A stronger test of generality

**[DISPROVED]** High entropy compared with the list exponent, a fixed-point-free involution, uniformly bounded opposing lists, monotone gap sets and a favorable composition do not imply an effective rate in the general class. The four-letter construction (24)–(26) has these properties and noncomputable entropy. The same construction disproves automatic existence of legal length changes, automatic score variance under the full conditional law, and automatic isolation of the top endpoint root. It does not impose every negative pair. In particular its long periodic middles would violate the locked rules.

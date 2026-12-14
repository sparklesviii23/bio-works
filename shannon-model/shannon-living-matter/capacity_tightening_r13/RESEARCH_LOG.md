# Round 13 research ledger

**Sole author — Pomirleanu Vlad-Andrei**

## Starting point

The audited model is the finite word predicate in `formal/DNA/SantaLucia.lean`, SHA-256
`1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`.
Only whole-word GC is deferred. Decimal constants in checked inequalities represent rationals.
Logs in entropy statements are base two.

* The pre-GC predicate uses strict rejection at integer energy less than $-\tau$, one terminal charge at the left outer base, loop $\ell=j+1-i-2k\ge3$, and Watson–Crick reversal. The floor is evaluated even in table gaps. In particular $\mathrm{hp}(13)=512$ and $\mathrm{hp}(14)=510$. Monotonicity is safe from 30 onwards. Run length is at most three. Four G triples at successive start distances 4 through 10 are forbidden. Duplex and distance predicates belong to a different question.
* The original checks are replayed from copies. Paths in the repository outside new rounds are read-only. The main manuscript and older rounds have different historical enclosures. The authoritative model and the best verified inequality are separate inputs.
* [EXACT THEOREM] The extremal-measure proof in Round 8 works on the two-sided shift, including at the endpoints. Every tilt admits a full-pressure recurrent support. The argument and its limitations are in the theorem insert.
* The programs from Rounds 10, 11, 12 and both Round 9 checks returned status zero in the copied tree. Both Round 12 obstructions are independently checked in this round. The five-pair witness for extension A coexists with a six-pair witness.
* The direct comparison initially tests monotonicity via the two extreme-composition subalphabets, where the limits of the tilted spectral problems can be determined exactly. No mean-GC conclusion is inferred from those limits.

## Research directions

1. Recover pressure on a recurrent support, examine the boundary cases and prune words of small conditional mass without a positive continuation bound on all histories.
2. Count the cost of the right arm as a function of its left arm. A long free loop cannot be paid for at an excessive exponential rate. Explore distributing charges over their release times.
3. Study which pressure differences admit certified cancellation. Test the sign of a proposed inequality before using it.
4. Identify hypotheses which imply composition preservation independently of uniqueness. All claims about the locked model require a separate check of these hypotheses.

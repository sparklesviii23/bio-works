# Finite-state conditioning at threshold zero

Pomirleanu Vlad-Andrei

**[EXACT BOUND]** Equality of filtered and unfiltered capacities remains open in the [locked model](../capacity_tightening/BASELINE_LOCK.md). The [proof](LATEX_THEOREMS_DROPIN_R12.tex) improves the full-model frequency enclosure, proves equality for an infinite family of relaxations and gives two obstructions to extending the argument.

## Full model

**[EXACT BOUND]** Write P for pre-GC base-two pressure at threshold zero. Every stationary entropy maximizer has GC mean in the interval
\[
 0.2556<P'_-(0)\le P'_+(0)<0.6811
\]
in the sense that its mean lies between the two slopes, inclusive. The [previous enclosure](../capacity_tightening_r9/CERTIFIED_BOUNDS_R9.md) was (0.247, 0.695). The new calculation uses every span through 17 and the run rule for the tilted upper bounds. It drops NoGQ only for these upper comparisons. The full capacity interval remains \(1.76277386<C(0)<1.94764223\) bits/nt. Neither endpoint slope is yet certified to lie in the required interval [0.4, 0.6].

## What the change of measure proves

**[EXACT BOUND]** The base B includes runs, NoGQ and every negative stem through span 15. On the positive support of the transfer column, every allowed next edge has conditional probability at least \(1/(4\cdot6.52)\). Any specified m-letter continuation has probability at most \(6.52(3.876056)^{-m}\). The number of distinct right arms of length k capable of a negative match to any fixed B-legal past is at most \(28+1.415(3.114)^k\). This last bound applies to the actual model as well.

**[EXACT BOUND]** Keep B and impose every loop for all arms of length at least K. For every \(K\ge40\) this relaxation has a filtered entropy limit equal to its unfiltered pressure at zero and at least \(\log_2(3.82)\) bits/nt. For \(K\ge44\) it is at least \(\log_2(3.86)\), strictly above the [full-model upper bound](../capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md) of \(\log_2(3.857436)\). Hence some omitted constraints have a strictly positive combined entropy cost. The relaxed lower rates cannot be assigned to the full model.

**[EXACT BOUND]** At K = 40 the remaining tests have spans above 15 and arm lengths 4 through 39. Three pairs have maximum score 448, insufficient at loop lengths 10 and above. The remaining set is finite because the loop cost diverges for fixed arm length. Adding these tests changes the conditioning measure. The long-arm estimate on the number of matches persists, while the column bounds require a new proof.

## Why worst-case conditioning fails

**[EXACT BOUND]** A 37-letter fully legal word with 18 GC letters has no legal next letter. All four extensions lie on periodic paths satisfying every span through 22 and every arm length at least 7. A five-pair violation kills each extension under the full rule. Merely requiring infinite continuation in that relaxed language cannot exclude this history.

**[EXACT BOUND]** Independently, four distinct four-pair first failures from a single pre-GC legal prefix cost at least \(4/b^3\) in the scalar worst-case comparison. This exceeds the entire available growth margin at every b that could pass the displayed span-15 low-GC test. A proof retaining this base and tilt must improve on charging the same worst-case count at every prefix. The obstruction does not rule out conditioning on a smaller support or summing losses according to the actual distribution of histories.

## Replay

Run `python3 -I -B verify_r12.py` from this directory. The [verifier](verify_r12.py) uses the Python standard library and a C++17 compiler. It hashes the reference Lean file and [transfer kernel](base.cpp), tests one-bit mutations on temporary copies, enumerates both counterexamples directly and reconstructs both transfer comparisons. The full-model conclusions use the published numerical inequalities from the linked prior rounds as inputs. This replay does not rerun their proofs. The insert compiles with amsmath in an article wrapper.

**[EXACT BOUND]** Weighted moment products are below \(4\cdot2^{32}\cdot21000000\), and the quotient updates are checked before narrowing. For the GC iterations each entry is at most \(10^8+42\) because the normalizer is the unrestricted row sum. Even after multiplying the row product by 1000 for the final comparison the numerator fits unsigned 64-bit arithmetic. All final rational comparisons use Python integers.

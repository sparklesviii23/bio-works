# Research record

## Track 3

* The recurrence was tested as a C++ prototype first (`cpp/cubic.hpp`): 0 mismatches with enumeration and with RNAfold reference energies.
* One proof for all algebras: the program is written with abstract operations, and correctness is a statement about a relation between program values and a commutative semiring. MFE, multiplicity, density of states, partition function and interval bounds are instances.
* The kernel can run the programs for 8 to 16 sites (`Examples.lean`, 25 s).

## Track 2

* First idea: count pairs that are stacked on both sides, as in `turner-designability`. It fails for stems with bulges, whose energy is negative without such pairs. Replaced by openings between arbitrary neighbouring loops.
* The worst case of an opening is 720 dcal/mol for all shapes. Bounds by pair type alone give 820 (`data/type_bounds_log.txt`); the cases stack + 1×1 and stack + 2×2 need the letters, or the comparison of mismatches with 2×2 loops.
* The energy bound allows junctions with two isolated hairpins and a short closing helix with a surplus of only 90. This weak case is the reason for the factor 38 in the universal ceiling; it was not checked whether words attain it.
* Words: homopolymer helices lose occupancy quadratically because of slippage, random GC words about 2.4·10⁻⁵ per pair, runs of 20 to 26 letters 1.16·10⁻⁵ per pair.
* Literal question of 2B: refuted by the open chain and by tails of `A`.

## Track 1A

* Attempt at hardness: stacked bridges with the labels of `rna-complexity`. The state of a wire is no longer forced: a helix with two pairs has four labels from C and G, and clusters may carry different letters.
* Full-degree loops would force all labels, but then a long-range constraint over a distance `r` needs a complete tree with about `13^r` helices. No reduction was found in this way.
* Census and random tests showed the opposite of hardness, and the rule "different labels around every loop" turned out to be almost sufficient. The additional condition for helices that touch both neighbours was found from the smallest counterexample with helices of three pairs.
* `θ = 0` and five helices: a game on the states of closing helices showed which loops can be labelled. The first versions had 130 to 213 states and needed look-ahead. They became small after three observations: long helices and hairpins can carry A–U as their second pair without any risk; two touching helices may share a label if `θ ≥ 1`; a helix with two pairs that starts with A–U cannot slide, because its second pair would be isolated.
* A first enumeration of conflicts was incomplete: it missed the rival in which a helix with at least three pairs slides to another unpaired `A`. The Lean proof forces this case to appear (`Conflict.openR`), and the rule avoids A–U at the outer end of long helices.
* One shape stays outside the rule: five helices, all inner ones with two pairs, no hairpins, all separated. The four labels from C and G and the closing helix are then in conflict, and an A–U label needs information about the next loop.
* Large loops: the exchange argument needs helices that stay canonical after the loss of their outer end. Helices with exactly three pairs are therefore exchanged as a whole.

## Track 1B

* Isolated-pair gadgets have positive energy for every word, so they are excluded by the open chain.
* Membership in NP follows from the verified program with multiplicities.
* Gadget search: in all words up to length 15, couplings between two pairs are common at distance 0 to 2 and mostly come from the energy budget (two weak end pairs at once make a short helix too weak). Between two motifs, a helix with six pairs removes every coupling of end types. Chains of helices with two pairs lose it after two interior loops.
* Memory: `Complexity.FiniteWobble` of `rna-complexity` needs about 11 GB. With a limit of 20 GB it is compiled directly, and the theorems of that project are imported.

## Literature

* Section 8 of `CANONICAL_OCCUPANCY_FOLDING_RESULTS.md`. The important finds are the preprint by Foote (same theorem as `isolated_NPComplete`) and the WABI 2026 paper on stack maximization (closest model).

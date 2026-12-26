# Finding a sequence or ruling one out

**Pomirleanu Vlad-Andrei** · December 2026

[Study](../README.md) · [Paper](../paper/main.pdf) · [Results](../results/README.md)

The two programs approach the same puzzle from opposite directions. [outside_in_beam](outside_in_beam/) searches for one sequence that makes the requested fold win. [joint_motif_refuter](joint_motif_refuter/) looks for a small part of the fold where every assignment of letters permits a rival. A search that runs out of time leaves the question open.

## Build the programs

Start in `eterna-open/methods/` with `make` and a C++17 compiler installed. The Python helpers also need the ViennaRNA module `RNA`, version 2.6 or later. The [parent guide](../README.md#reproduce) gives the full setup.

## Try both programs

Run these commands from `methods/`. The first looks for a small hairpin. The second writes evidence about a different target to a fresh temporary folder.

```sh
make
outside_in_beam/outside_in_beam seed '(((...)))' -t 1 -v 1
out=$(mktemp -d)
joint_motif_refuter/joint_motif_refuter '((..((....)(((....)))..)).)' -o "$out"
```

For the hairpin, a positive margin means that the target beats its closest rival. For the second example, look for one target refuted with at most three loops. The [study](../README.md) explains how the results were checked independently.

The reference commands below use `TARGET` for a structure in dot-bracket notation. A dot is an unpaired position. Matching parentheses indicate a pair. Quote the structure so the shell passes the parentheses to the program. Replace `OUT` with a path for the output.

<details>
<summary><b>Energy model and units</b></summary>

Energy model: ViennaRNA 2 defaults, i.e. Turner 2004 (`include/rna_turner2004.par`), `-d2`, 37 °C, at most 30 unpaired sites in a bulge or internal loop. Criterion: the target is the only structure with the minimum free energy. *Margin* = energy of the best other structure minus energy of the target, exact, in dcal/mol (0.01 kcal/mol); a design has a positive margin.

</details>

## Search for a working sequence

```
outside_in_beam/outside_in_beam beam TARGET -t 300 -v 1
outside_in_beam/outside_in_beam seed TARGET -t 300 -v 1
outside_in_beam/outside_in_beam anneal TARGET -t 300 [-lib 1]      # baselines
```

`beam` is for a loop with many short arms. In the Turner 2004 model a multiloop branch counts −0.9 kcal/mol, so a helix of two or three pairs can wrap ten branches at almost no cost, and arms that are good alone fail together. The program contracts everything that is not yet placed to its boundary pair, enumerates the two outermost arms exactly, and places the other arms inwards. Opening a contracted branch only adds rivals, so partial words with a small margin can be cut. (The letters of a contracted pair are provisional, C-G; therefore the cut is a heuristic, and the final margin is computed for the complete word.)

`seed` is for targets with junctions of long arms. It tests each junction with one complete arm as a motif, fixes the arm that resists longest to letters of a motif design, and anneals the rest. If a motif is refuted, the target has no design; the certificate is printed.

The result is exact for the engine in `include/`. Confirm words with `RNAfold` and `RNAsubopt` (`tools/verify_design.py`, `tools/validate_cli.sh`).

## Rule out every sequence

```
joint_motif_refuter/joint_motif_refuter TARGET -o OUT
joint_motif_refuter/joint_motif_refuter -i TARGETS.txt -o OUT -k 3 -K 5 -t 8        # lines "ID STRUCTURE"
joint_motif_refuter/check_certificates.py OUT TARGETS.txt                            # independent check
joint_motif_refuter/lean_export.py OUT/certs/ID.tree TARGET NAME TITLE > NAME.lean   # Lean 4 module
```

A motif is a connected set of loops whose boundary pairs are kept. With `-d2` the energy of a loop depends only on its own letters, so a motif without a design excludes every target that contains it. The program tests motifs in the order of their size. For each motif a short annealing search looks for a design. If there is none, a decision tree over the letters is built; every leaf has a rival motif that is at least as good for all words of the leaf. The energy difference is a sum of loop terms; terms that share open letters are maximized **jointly** (up to 20,000 letter combinations), which closes leaves much earlier than separate bounds.

* `refuted`: proof, with certificate. `designable`: a word is given; this says nothing about the target. `undecided`: time limit.
* Not refuted does **not** mean designable.
* Results are deterministic except for motifs that run into the time limit.
* `run_sliced.sh` runs the same program in slices of two minutes and shares a lock with other jobs.

`check_certificates.py` shares no code with the C++ program: energies come from the ViennaRNA library, the maximum at every leaf is computed exactly by variable elimination, every refuted target is expanded to full length, and forged and truncated certificates must be rejected.

The soundness theorem behind the certificates is proven in Lean 4: `../formal/Motif/MotifSoundness.lean` (`exists_rival`, `never_mfe`, `never_unique`).

## Files

`include/full_turner.hpp` energy model and reference folding (copy from `turner-designability`); `include/fast.hpp` vectorized exact folding with the two lowest energies and a partition function shifted by the MFE (NEON, with a portable fallback); `include/motif.hpp` motifs; `include/prover.hpp` the decision-tree prover.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

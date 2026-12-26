# Five questions about keeping an RNA fold

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#reproduce-the-certificates)　✦　[Credit and reuse](#credit-and-reuse)

Pomirleanu Vlad-Andrei

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25073561.svg)](https://doi.org/10.5281/zenodo.25073561)

[Shared paper](../rna-switches-and-knots/paper/main.pdf) · [Detailed results](GRAND_FRONTIERS_RESULTS.md) · [Verification log](formal/verify_all.log)

**Can one working sequence turn into another, one letter at a time, without losing the fold?** For one target there are exactly twelve successful sequences. Connect two whenever they differ at a single position. The result is six separate groups. A path between groups must pass through a sequence that fails the design test. If two paired letters can change together, three groups remain.

The other four questions concern the difficulty of escaping a wrong fold, the effect of temperature, the competition between folding alone and binding to a second copy, and the freedom to change an RNA sequence while keeping the same protein.

## Inside this folder

The [data](data/) hold the examples, the [programs](tools/) repeat the searches and the [formal proofs](formal/) check the stated guarantees. The manuscript is shared with the [switches study](../rna-switches-and-knots/).

## Reproduce the certificates

Start in `rna-design/`, one level above this folder. The [main package instructions](../rna-switches-and-knots/README.md#reproduce-the-certificates) list the prerequisites. Use its setup script to install and check the bundled Turner library, then run this project's verifier in sequence.

```sh
sh rna-switches-and-knots/setup.sh
(cd rna-grand-frontiers/formal && LEAN_NUM_THREADS=1 lake exe cache get)
LEAN_NUM_THREADS=1 sh rna-grand-frontiers/formal/verify_all.sh
```

A successful run ends with `== all checks passed`. The verifier uses the pinned Lean and Mathlib versions and writes a new [verification log](formal/verify_all.log). To regenerate scans and certificate data, run `sh tools/reproduce.sh` from this project in a separate checkout with a C++17 compiler and no concurrent Lean build. The optional `search` argument also repeats heuristic searches. The checked-in certificate data suffice for the Lean checks above.

<details>
<summary><b>The five results and their certificates</b></summary>

| Result | Main certificate |
| --- | --- |
| Neutral networks | Exactly 12 designs in six point-mutation components for one target. Three components remain with pair exchanges. A separate walk changes all 23 sites of a bulged stem. |
| Folding funnels | Two words share a fold. The exact barrier from a trap is 11.70 kcal/mol for one word. The exact funnel constant for the other is 1.90 kcal/mol. |
| Temperature intervals | Four folds retain unique optima and probability of at least 98.60% at every real temperature from 20–42 °C. A separate sequence has three optimal-fold phases. |
| Homodimers | At 1 mol/L a domain-swapped dimer beats two targets by at least 0.60 kcal/mol. Five designs have a positive corrected gap to every dimer structure up to 1 µmol/L. |
| Fixed translation | Two words meet synonymous, folding, and sequence-pattern constraints. An exhaustive proof excludes all 18,432 synonymous words for a separate fold. |

The [results report](GRAND_FRONTIERS_RESULTS.md) gives exact models, witness data, and theorem names. The [verification log](formal/verify_all.log) records 45 modules built and replayed one at a time. The [audit list](formal/audit/Headline.lean) names 88 headline declarations. Their reported axiom dependencies are limited to `propext`, `Classical.choice`, and `Quot.sound`. The source and parameter scans also passed in the recorded run.

</details>

## Credit and reuse

Use [CITATION.cff](CITATION.cff) for the companion software and cite the [main manuscript](../rna-switches-and-knots/paper/main.pdf) for the combined results. The [Zenodo metadata](.zenodo.json) describes this companion component of the archive, which is published together with the main manuscript as [doi:10.5281/zenodo.25073561](https://doi.org/10.5281/zenodo.25073561). Original code is under MIT. Original prose and figures are under CC BY 4.0. See [LICENSE](LICENSE).

If you use a result from this study, please credit Pomirleanu Vlad-Andrei and link to the relevant proof, calculation or figure. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [Repository terms](../../../../LICENSE)

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new

[↑ Bio Works · Study index](../../../../README.md#study-index)

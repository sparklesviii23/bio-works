# The RNA design companion

[Open the companion](https://sparklesviii23.github.io/bio-works/rna-designability/) · [Study](../README.md) · [Paper](../paper/main.pdf)

**What makes a sequence fail?** In the first puzzle, the silver arcs show the requested pairs. Place letters on the beads. If a red rival appears, the sequence allows another fold with an equal or better score. Change a letter and watch which pairs become possible.

| View | What to try |
| --- | --- |
| Play | Work through six puzzles. The final target has no solution under its rules. |
| Discoveries | Change the size of an example and follow the result back to the paper. |
| Sandbox | Enter a fold, choose the pairing rules and inspect a proposed sequence. |

Progress stays in the browser. The page can use local fonts when offline.

## Launch it locally

Open [index.html](index.html) directly for the small examples. For large targets, use a local server so the calculations can run in a background worker. Start inside `companion-app/` with Python 3.

```sh
python3 -m http.server 8000 --bind 127.0.0.1
```

Open <http://127.0.0.1:8000/>. Stop the server with Ctrl+C or run the next commands in another terminal in the same folder.

## Check a fold from the command line

The command-line tool needs Python 3 only. Parentheses show which positions pair. Dots mark unpaired positions. The first example deliberately returns `NO DESIGN` and exit status 1. The next examples change the rules, supply a sequence or generate a target.

For the same structure, model and starting seed, [the Python checker](cli/rna_cert.py) and the web app use the same search order and return the same sequence.

```bash
python3 cli/rna_cert.py "(..)(..)(..)" --model iso
```

```bash
python3 cli/rna_cert.py "((((((...))))))" --model bal
```

```bash
python3 cli/rna_cert.py "((((...))))((((...))))" --model iso --word GGGGAAACCCCGGGGAAACCCC
```

```bash
python3 cli/rna_cert.py "$(python3 cli/rna_cert.py --family repeat --k 2)" --model iso
```

Add `--json` for machine-readable output. The exit status is 0 when a design is certified. Python runs the O(n³) DP about a hundred times slower than the browser, so use the web app for the thousand-site witnesses.

## Tests

```bash
node test_solver.mjs
```

The suite needs Node.js and Python 3. The current version reports `93 passed, 0 failed`. The checks cover the following cases.

- hand-checked optimum counts;
- exact decisions matching `PumpBoundary` and `TripleWitness`;
- the recorded wobble witnesses: seam-12 source 378/1 and 756/1, arm-15 357/1 and 714/1, the 1,684-site witness's shape, and the seam-12 insertion reproducing the arm-16 Y byte for byte;
- the native host strings against the Lean evaluation in `host-eval.txt`;
- every Lean balanced word, and all six gap49 witnesses;
- the R1/R2 construction;
- agreement between the browser core and the CLI on twelve design problems across all six models.

## Files

| File | Role |
|---|---|
| `index.html`, `styles.css` | page and typography (Cormorant Garamond, EB Garamond, JetBrains Mono) |
| `app.js` | three tabs: Play (puzzle levels, brushes, hints), Discoveries (plates, sliders), Sandbox (editor, certificate inspector) |
| `levels.js` | the six Play levels, each checked against the solver |
| `canvas-engraving.js` | stipple/mezzotint renderer: arch and planar views, starbursts, breathing dust |
| `rna-core.js` | exact DP, rival extraction, constructions, exhaustive decision, families, theorem table |
| `solver-worker.js` | runs the core off the main thread |
| `presets.js` | the six gallery plates |
| `data/witnesses.json` | witness structures and words copied verbatim from the workspace |
| `cli/rna_cert.py` | command-line twin of the core |
| `test_solver.mjs` | tests, including a check that the bundle is current |
| `build.mjs` | joins the modules into `companion.bundle.js` (no dependencies) |
| `companion.bundle.js` | generated; the script `index.html` loads |
| `data/witnesses.js` | generated from `data/witnesses.json` |

<details>
<summary><b>Scoring, certificates and the gallery</b></summary>

## The model

A structure is a noncrossing partial matching of the sites. A pair (i, j) is allowed when j − i > θ and its letters pair in the model, and the score is the sum of the pair weights. A word **designs** a target when the target is its *unique* maximum-score structure.

| Model in the app | Pairs and weights | θ | Extra demands |
|---|---|---|---|
| Strict Watson–Crick (θ = 1) | AU, GC = 1 | 1 | — |
| Strict Watson–Crick (θ = 2) | AU, GC = 1 | 2 | — |
| Isolated Pairs | AU, GC = 1 | 0 (adjacent pairs allowed) | — |
| Wobble GU — Unweighted | AU, GC, GU = 1 | 0 | — |
| Wobble GU — Weighted | AU, GC = 2; GU = 1 | 0 | — |
| Balanced Design | AU, GC = 1 | 0 | 2n ≤ 5·GC ≤ 3n, max run ≤ 3 |

## What the page can certify, and how

The inspector keeps three kinds of evidence apart.

- **Certified by Lean theorem.** The designer first tries a construction proved in Lean whose hypotheses hold for the target: the general-k R1/R2 word (`ContourProof.all_targets`), `stackWord`, `hairpinWord` and `sibWord` (`RNA.Balanced.Cover`). For G1 targets with at most nine branching faces in the wobble models, `SixPair.Planted.nine_allC` guarantees that an all-C design exists, and the designer searches in that shape. Gallery plates also attach the Lean theorem that settles their exact target.
- **Verified by exact DP in browser.** Every word is checked by an exact interval dynamic program. It computes the maximum score and the number of maximum structures, saturating at 2⁵², so "1" means a certified unique optimum. The cost is O(n³). A 1,684-site Y takes a few hundred milliseconds.
- **Obstruction / rival fold.** When the target is not the unique optimum, the solver extracts an actual rival. It walks the target's own decomposition and leaves it at the first interval where another optimal choice exists, so the rival is optimal. The engraving shows it in rust below the baseline.
- **Decide exactly.** For small targets (up to about 30 sites) the exhaustive search is a complete decision. It assigns letters from right to left, filling one DP row per site. It prunes a branch as soon as a target-closed interval no longer has the target as its unique optimum, because a rival inside such an interval extends to a rival of the whole target. Letter symmetries of the model fix the last site. This reproduces `PumpBoundary.boundary` and `TripleWitness.obstruction` in well under a second.

When the local search fails to find a design, the page says so. That is never presented as a proof of impossibility.

## Gallery of Discoveries

| Plate | Paper section | What it shows | Lean declarations |
|---|---|---|---|
| I · 9 vs. 10 branches | 5, wobble | k-slider over G1 caterpillars with k branching faces; the 1,684-site 10-branch obstruction | `SixPair.Planted.nine_allC`, `SixPair.Chart.Semantics.concrete_exclusion`, `SixPair.WeightedSemantics.no_design` |
| II · 15 vs. 16 arms | 5, wobble | the 1,332-site arm-15 Y with its designer, verified live; the 1,420-site arm-16 Y | `SixPair.ShortRun.certificate` |
| III · seam 12 | 5, wobble | the 1,418-site source (unit 378, weighted 756, both unique) and its one-pair expansion | `SixPair.Seam12Witness.certificate`, `SixPair.ShortRun.certificate` |
| IV · antichain | 3, isolated pairs | r-slider over T(r) = L·G(Fʳ(H))·L; exact decisions for `(..)(..)(..)`, the pump boundary and the 26-site triple witness | `RepeatWindows.undesignable`, `RepeatCatalogue.no_bounded`, `ChainObstructions.no_finite_catalogue`, `EligibleAntichain.antichain`, `ExchangeColor.designable_iff`, `PumpBoundary.boundary` |
| V · no finite motifs | 4, θ ≥ 2 | k-slider over the native host chain (× = blocked site) | `…Windows.Native.bad_host`, `…no_plain_forbidden_cover`, `…unbounded_cores`, `RNA.Hairpin.Locality.Forest.plain_no_finite_forbidden_cover` |
| VI · balanced | 6, balanced | hairpins, stacks and sibling pairs with the Lean words; gap49 witnesses for GC 22–27 | `…stack_balanced_design`, `…hairpin_run_three_design`, `…sib_run_three_design`, `RNA.Balanced.Gap49.relaxation_gap`, `RNA.Balanced.Compressed.optimize_spec` |

Two honest notes on scope:

- The ten-branch exclusions are kernel-checked semantics plus a runtime evaluation of their Boolean premises. Plate I says so.
- The arm-16 certificate `SixPair.ShortRun.certificate` settles the arm threshold at 16 in both models. Plate II says so.

</details>

<details>
<summary><b>Rebuild or publish the companion</b></summary>

### After editing the code

The ES modules (`rna-core.js`, `presets.js`, `levels.js`, `canvas-engraving.js`, `app.js`) are the source. `build.mjs` joins them into `companion.bundle.js` and regenerates `data/witnesses.js` from `data/witnesses.json`. It needs only Node:

```bash
node build.mjs
```

`node test_solver.mjs` fails if the bundle is out of date.

## Publish on GitHub Pages

The app is live at **<https://sparklesviii23.github.io/bio-works/rna-designability/>**.

The workflow `.github/workflows/pages.yml`, at the root of the `bio-works` repository, deploys it on every push to `main` that touches `companion-app/`. The site is laid out with one folder per project: the landing page `site/index.html` sits at <https://sparklesviii23.github.io/bio-works/>, and this app sits under `rna-designability/`. It runs `node test_solver.mjs` first, and a failing test or a stale bundle stops the deploy. You can also start it by hand from the repository's **Actions** tab (**Deploy bio-works to GitHub Pages → Run workflow**). Pages is set to **Settings → Pages → Source: GitHub Actions**.

Theorem paths in the app link to `https://github.com/sparklesviii23/bio-works/blob/main/studies/molecular-biology/rna-design/rna-designability/` (the constant `REPO_BASE` in `app.js`). All other paths in the app are relative, so the folder also works from any other static host.

</details>

## Provenance

The structures and words in `data/witnesses.json` are copied from the certificate files of this package, relative to the `rna-designability` folder:

- `witnesses/wobble/y19-unit/g1-y-compact-witness.db` — 10-branch obstruction (1,684 sites)
- `witnesses/wobble/y16/short.db` — arm-16 Y (1,420 sites)
- `witnesses/wobble/y15/end.db`, `witnesses/wobble/y15/word.txt` — arm-15 Y and its designing word
- `witnesses/wobble/seam12/seam12-record.json` — seam-12 source and its word
- `witnesses/balanced/gap49-words.json` — gap49 words
- `witnesses/hairpin/host-eval.txt` — native hosts

The R1/R2 construction follows the proof of `ContourProof.all_targets` (`formal/IsolatedPairs/ContourProof.lean`). The balanced words follow `Stack.lean`, `HairpinDesign.lean` and `Sibling.lean` in `formal/BalancedDesign/`, definition by definition.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

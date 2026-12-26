# Checking the RNA design proofs in Lean

[Study](../README.md) · [Paper](../paper/main.pdf) · [Large certificates](../witnesses/)

A sequence that works gives one example. A claim that *no* sequence works must cover every possible assignment of letters. Lean checks the logical steps in these arguments. The library table below connects each part of the paper to its proof files.

Start in `rna-designability/formal/` with [Elan](https://github.com/leanprover/elan) installed. Lake downloads the project dependencies. The first command retrieves prebuilt mathematics libraries. The second builds the proofs and checks their assumptions.

## Build and check

```bash
lake exe cache get
sh verify_all.sh
```

A successful run ends with `== all checks passed`. The script writes `verify_all.log` and performs four checks.

1. a build of the four libraries, one module at a time (`build_sequential.sh`), so that at most one `lean` process runs; set `LAKE_JOBS=0` for a plain parallel `lake build`, which is faster but needs much more memory;
2. `leanchecker` on every module, one at a time;
3. `#print axioms` for each headline theorem listed in `audit/headline.json`; only `propext`, `Classical.choice` and `Quot.sound` are accepted;
4. a scan of all sources for `sorry`, `admit`, `native_decide`, `bv_decide`, `ofReduceBool`, `axiom`, `implemented_by` and `@[extern]`.

Set `SKIP_LEANCHECKER=1` to skip step 2.

<details>
<summary><b>Pinned versions and imported definitions</b></summary>

Toolchain `leanprover/lean4:v4.34.0-rc1`, Mathlib `v4.34.0-rc1`, and the RNA library of A. S. Jogalekar at commit `bf7541f36d03d935f44745d4fc0a2ffc5f5e20be` (<https://github.com/ajogalekar/rna-at-most-two-short-helices>).
The RNA library supplies `SecondaryStructure`, `UniqueDesigns`, `MotifFree` and the maximal-helix predicates.

</details>

## Libraries

| Library | Paper section | Headline declarations |
|---|---|---|
| `IsolatedPairs` | 3 | `ExchangeColor.designable_iff`, `GapBasis.designable_iff_avoids`, `RepeatWindows.undesignable`, `EligibleAntichain.obstruction_spec`, `EligibleAntichain.antichain`, `RepeatCatalogue.no_bounded`, `ChainObstructions.no_finite_catalogue`, `PumpBoundary.boundary`, `ContourProof.all_targets` |
| `HairpinMinimum` | 4 | `RNA.Hairpin.M5Family.unique_m5`, `RNA.Hairpin.MarkedFace.unique_marked_face`, `RNA.Hairpin.Locality.Forest.BandControl.all_positive_marked_depth`, `RNA.Hairpin.Locality.Forest.plain_no_finite_forbidden_cover`, `RNA.Hairpin.Locality.Forest.deep_plain_core`, `RNA.Hairpin.Locality.Windows.Native.bad_host`, `…Native.no_plain_forbidden_cover`, `…Native.unbounded_cores` |
| `WobbleModels` | 5 | `SixPair.Planted.nine_allC`, `SixPair.StackInsert.nine_insert`, `SixPair.Chart.Semantics.concrete_exclusion`, `SixPair.WeightedSemantics.no_design`, `SixPair.ShortRun.certificate`, `SixPair.UniformY.lowerCertificate`, `SixPair.UniformY.upperCertificate`, `SixPair.Seam12Witness.certificate`, `CommonGap.mixed_designs`, `CommonGap.separation`, `DirectInput.decideTarget` |
| `BalancedDesign` | 6 | `RNA.Balanced.Cover.unique_of_ranked_cover`, `…stack_exact`, `…hairpin_run_three_design`, `…sib_run_three_design`, `RNA.Balanced.Obstruction.thirteen_obstruction`, `RNA.Balanced.Gap49.relaxation_gap`, `RNA.Balanced.Compressed.optimize_spec` |

Each module is `formal/<Library>/<Module>.lean`; for example `ExchangeColor.designable_iff` is in `IsolatedPairs/ExchangeColor.lean`.

## Runtime certificates

Some declarations in `WobbleModels` have type `IO (PLift P)` or return `Option (PLift P)`.
Their proofs of `P` come from kernel-checked soundness theorems applied to Boolean checks (chart validity, clause reasons, `Std.Tactic.BVDecide.LRAT.check`).
The Boolean checks read certificate files at run time; the build does not run them.
`../witnesses/replay.sh` runs them.
These runs trust the Lean compiler and runtime in addition to the kernel.
They do not use `native_decide` or any added axiom.

The four files in `WobbleModels/data/` are read with `include_str` during the build: the 1,684-site and 1,420-site targets and their role charts.

Several finite checks use `decide +kernel`, which reduces in the kernel and adds no axiom.

## Credit and reuse

If you use this material, please credit Pomirleanu Vlad-Andrei and cite the [study](../) and the specific file or revision you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../../README.md#study-index)

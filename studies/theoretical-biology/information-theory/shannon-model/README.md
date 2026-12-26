# The Shannon Capacity of Living Matter

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#verify-the-interval)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei · December 2026**

[Read the paper (PDF)](shannon-living-matter/paper/main.pdf) · [LaTeX source](shannon-living-matter/paper/main.tex) · [Bibliography](shannon-living-matter/paper/refs.bib) · [Citation](shannon-living-matter/CITATION.cff)

**How much information fits in a strand of DNA?** At each position there are four possible letters. With no restrictions, ten positions give 4¹⁰ possible strings, enough to store 20 bits. A rule that excludes certain folds removes some strings. The question is how quickly the number of usable strings grows as the strand gets longer.

For the single-stem DNA model at threshold zero, the current bounds put the answer between **1.76277386 and 1.94764223 bits per position**. The lower bound guarantees enough usable strings to reach a given rate. The upper bound rules out higher rates. The exact value remains open.

The paper also asks how much freedom remains to encode a second message when an RNA sequence must already specify a protein. Several groups of three letters can specify the same amino acid. The choice between them leaves room for information, but a change can also affect how the RNA folds.

## Which numbers are in the paper?

The [manuscript](shannon-living-matter/paper/main.pdf) reports an earlier interval. The [Round 9 calculation](shannon-living-matter/capacity_tightening_r9/CERTIFIED_BOUNDS_R9.md) raises the lower bound. [Round 6](shannon-living-matter/capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md) supplies the tighter upper bound. Later rounds study related questions and leave this interval unchanged.

The [research folder](shannon-living-matter/README.md) contains the manuscript, theorem index and checks. The [Phase 6 reports](shannon-living-matter-v6/) record earlier results and corrections. The original six Lean workspaces and raw data are separate.

## Verify the interval

From `shannon-model/`, run these two commands sequentially with Python 3.9+ and a C++17 compiler named `c++` supporting unsigned 128-bit integers.

```sh
python3 -B shannon-living-matter/capacity_tightening_r9/verify_all_certificates_r9.py
python3 -B shannon-living-matter/capacity_tightening_r6/verify_all_certificates_r6.py
```

These checks run offline. Allow several minutes and several gigabytes of free memory for each. Let the first finish before starting the second. The output uses units of one hundred-millionth of a bit. For example, `176277386` means 1.76277386 bits per position.

## Rebuild the paper

With Tectonic installed, start in `shannon-model/`.

```sh
cd shannon-living-matter/paper
tectonic main.tex
```

<details>
<summary><b>Exact bounds, later results and open questions</b></summary>

## Single-stem DNA capacity

**[EXACT BOUND]** At threshold zero, **1.76277386 < C(0) < 1.94764223 bits per nucleotide**. For every length $n \ge 6{,}655$, at least $3.39349964^n/2$ words meet all the constraints. The exact capacity remains open.

The [Round 9 proof](shannon-living-matter/capacity_tightening_r9/CERTIFIED_BOUNDS_R9.md) gives the lower and finite-length bounds. The [Round 6 proof](shannon-living-matter/capacity_tightening_r6/CERTIFIED_BOUNDS_R6.md) gives the upper bound. These independent integer certificates extend the results in the [Lean theorem index](shannon-living-matter/THEOREM_INDEX.md).

[Issue #1](https://github.com/sparklesviii23/bio-works/issues/1) tracks whether whole-word GC filtering changes the infinite-span capacity. The current bounds include results obtained after the manuscript.

## Rounds 10–14

**[EXACT THEOREM]** At threshold zero, every ergodic entropy maximizer gives equal conditional probability to all legal ways of refilling a fixed interval given its entire exterior. For a typical exterior the logarithm of the number of refills per site converges in mean to the full unfiltered entropy. A separate construction proves exact pressure and GC duality when both ends carry a prescribed 17-letter word.

**[CONJECTURE]** An ergodic maximizer has GC mean in the closed 40–60% band. This and effective convergence for the unrestricted threshold-zero model remain open. The certified capacity interval above is unchanged.

[Round 14 article, 60 pages](shannon-living-matter/capacity_tightening_r14/article_r14.pdf) · [Results and bounds](shannon-living-matter/capacity_tightening_r14/CERTIFIED_BOUNDS_R14.md) · [Proof map](shannon-living-matter/capacity_tightening_r14/PROVED.md) · [Open problems](shannon-living-matter/capacity_tightening_r14/OPEN_PROBLEMS.md) · [Verification](shannon-living-matter/capacity_tightening_r14/VERIFICATION.md)

| Round | Main result | Source |
|---|---|---|
| 10 | GC preservation and effective approximation for integer thresholds of 400 and above | [Report](shannon-living-matter/capacity_tightening_r10/CERTIFIED_BOUNDS_R10.md) |
| 11 | The sufficient threshold falls to 297 | [Report](shannon-living-matter/capacity_tightening_r11/CERTIFIED_BOUNDS_R11.md) |
| 12 | Threshold-zero mean bounds and a legal 37-letter word with no next letter | [Report](shannon-living-matter/capacity_tightening_r12/CERTIFIED_BOUNDS_R12.md) |
| 13 | Recurrent pressure, sparse erasures and a failure of monotonicity | [Article](shannon-living-matter/capacity_tightening_r13/article_r13.pdf) |
| 14 | Conditional entropy, prescribed ends, periodic approximation and limits of the general method | [Proofs](shannon-living-matter/capacity_tightening_r14/LATEX_THEOREMS_DROPIN_R14.tex) |

Run the Round 14 finite checks offline with Python 3.9 or later from this directory.

~~~sh
python3 -I -B shannon-living-matter/capacity_tightening_r14/verify_all_certificates_r14.py
~~~

The analytic proofs require mathematical review. The [replay record](shannon-living-matter/capacity_tightening_r14/REPLAY.txt) covers the exact finite checks. The manuscript, the locked Lean model and the earlier rounds retain their original scope.

</details>

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by] · [Study terms](shannon-living-matter/LICENSE)

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

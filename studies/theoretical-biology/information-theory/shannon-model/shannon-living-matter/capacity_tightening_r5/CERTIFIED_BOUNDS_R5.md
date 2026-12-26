# Round 5 | Counts at every sufficiently large length

**[EXACT BOUND]** Let \(N_n\) count admissible length-\(n\) words in the locked model. The new result is
\[
  N_n\ge\frac{3.39320^n}{2}\quad(n\ge10{,}000).
\]
In particular
\[
 1.76264646<\log_2(3.39320)
 \le\liminf_n\frac{\log_2 N_n}{n}\le C(0)
 \le\log_2(3.857708)<1.94774395 .
\]

| Certificate | Strict lower | Strict upper | Displayed width in bits/nt |
|---|---:|---:|---:|
| Round 4 | 1.76134910 | 1.94774395 | 0.18639485 |
| Round 5 | 1.76264646 | 1.94774395 | 0.18509749 |

The lower endpoint improves by 0.00129736 bits/nt. The upper endpoint uses the [Round 4 proof](../capacity_tightening_r4/CERTIFIED_BOUNDS_R4.md). The gap remains open. The old 1.913 estimate plays no role here.

The target is unchanged from the [baseline](../capacity_tightening/BASELINE_LOCK.md), including the exact integer extension at missing entries, the single outer-left terminal penalty, loop length at least three, strict negativity, four-run prohibition, quadruplex test and inclusive whole-word GC interval. The fixed reference file is `formal/DNA/SantaLucia.lean` with SHA-256 `1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789`. This is an independent integer proof outside Lean.

## Changes to the lower construction

1. **A new graph.** Path frequencies guided the choice of which opposing arm to retain. The certificate gives the complete set of 1,385,609 eleven-letter windows. The checker verifies the stronger local exclusions of GGG and opposing eleven-letter windows, and also the four-run test. These imply the corresponding full tests and eliminate all stems with at least eleven pairs on the lower language. Exactly 14,828 live continuation classes remain. The residual energy checks have 38,371 arms, 2,828,877 templates and maximum retained loop length 344.
2. **Check both ends of a loop.** A first failed extension has a shortest negative witness. A match between the loop and either arm producing a shorter witness is impossible for this choice. We allow two overlapping tests when they require conflicting letters somewhere in the overlap. This permits an exact subtraction. For loops of at least twelve letters the same positive operator tests the initial nine loop letters, so the proof can sum over lengths before applying that operator.
3. **Remember older letters only when needed.** The middle of a loop and the low-GC estimate use every negative-stem exclusion through span 17. Among 56,013,887 fourteen-letter contexts, storing extra history only for completions still possible adds 5,064,680 fifteen-letter contexts and 2,641,352 sixteen-letter contexts. The resulting 63,719,919 rows fit comfortably under the memory budget. At middle length 75 a componentwise inequality carries the estimate to every needed larger length.
4. **Count at every length.** Before GC filtering, all factors of live paths that pass the stem test remain in the language. A single length with fewer than \(b^n\) words, \(b=3.39320\), would contradict the divergent extension series by a geometric comparison on residue classes. The new weighted initial count then bounds the GC losses, including the first fourteen letters. The sum of both losses is less than \(b^n/2\) at 10,000 and its ratio to \(b^n\) decreases thereafter. This threshold is sufficient. No claim is made that it is optimal.

**[EXACT BOUND] Where this construction stops.** The unfiltered graph entropy is strictly between 1.78669881 and 1.78669965. The span-17 comparison gives an upper rate of \(\log_2(3.4242)<1.77576697\) on the admissible part of this graph. For this last conclusion the terminal weight on every counted live path is positive, since its final ten letters represent its live class. The matrix inequality at step 75 therefore bounds the growth even if some entries vanish. The Round 4 upper relaxation has entropy above 1.94764745. Even perfect counting of these two fixed languages leaves more than 0.17188048 bits/nt between their rates.

**[EMPIRICAL ESTIMATE] Discovery and rejected attempts.** Starting from Round 4, approximate forward and backward path counts estimated the probabilities of short factors. For a candidate arm we estimated its probability by the product of its prefix and suffix probabilities divided by their common interior probability. The search compared the larger probability in each opposing pair with a weighted sum over loop lengths. A trial graph with entropy near 1.78876 gave a trial charged rate about 1.76218 against a low-GC estimate near 1.76420. This failed the intended subtraction. Testing both ends improved the trial but left that design marginal. The selected graph capped the loop radius of still-opposing pairs at 345 during selection. This design parameter does not truncate the physical test. Every selected pair is checked independently, including the proof beyond loop 390. The discovery process supplies no trusted probability, energy or comparison to the verifier.

## A separate route to equality

The [proof insert](LATEX_THEOREMS_DROPIN_R5.tex) gives a sufficient criterion using **local conditional probabilities**. It accommodates arbitrarily large ratios between global Perron weights. It also permits GC compliance only at specified unbounded lengths, enough for the manuscript's limsup.

For each arm cutoff \(K\), use a source that passes the run, quadruplex and all stem tests up through \(K\) pairs, including every relevant loop length. At the specified GC lengths require every word to have probability at most \(C_K\lambda_K^{-n}\). In every history require each particular continuation of length \(m_K\) to have conditional probability at most \(\gamma^{-m_K}\). The new sufficient conditions for equality with a given upper factor \(\lambda_*\) are
\[
 \lambda_K\to\lambda_*,\qquad \gamma>3.127
 \text{ independent of }K,\qquad m_K=o(K).
\]
The constants \(C_K\) can grow without restriction. The chain rule controls the probability of a whole right arm. Summing the Round 4 bound on the number of such arms and inducting on survival gives the result. For example, **conditionally** at \(K=500,m=20,\gamma=3.35,z=0.999\), the charge in the theorem is below 0.000489, leaving a certified factor \(0.999\lambda\) if the source hypotheses hold. This example specifies a test, with no new numerical claim about the full model.

### Why these hypotheses are different

Consider an abstract source on four letters with two letters designated GC. This example isolates the probability and GC requirements. It does not impose the stem or run tests and gives no capacity bound for DNA.

There are \(\binom{10}{4}2^{10}=215040\) ten-letter blocks of GC count four. Use a collection of 131,072 such blocks for \(H=K^2\) consecutive independent uniform block choices, followed by a collection of 200,000 for the next \(H\), repeating periodically. Include a block beginning with a non-GC symbol in each collection. At every complete block boundary GC is exactly 40%. At lengths \(10n+1\) a fixed positive fraction of paths violates the lower GC cutoff. Thus exceptions have the full exponential growth rate. The whole-period growth factor per symbol is \(\lambda=(131072\cdot200000)^{1/20}\). The probability bound for full words holds with a constant depending on the period.

In the deterministic graph of prefix trees with a separate root per phase, the right Perron weights at the ends of the first \(H\) blocks differ by the factor \((200000/131072)^{H/2}\). This follows by applying the eigenvector equation over each ten-step tree. The Round 4 ratio condition fails. Yet any 1,000-symbol stretch contains at least 99 whole blocks. Every particular continuation has conditional probability at most \(131072^{-99}<3.19^{-1000}\). This gives a fixed local test while both earlier global tests fail.

**Unresolved step.** The construction certified for DNA above has a provable entropy ceiling. I have not constructed a family meeting the local test and approaching the upper factor, or proved equality of the two capacity endpoints. The sufficient criterion should not be read as a convergence theorem for the unverified family.

## Replay

```sh
python3 -I -B verify_all_certificates_r5.py
python3 -I -B verify_local_criterion.py
```

Python 3.9+ and a C++17 compiler named `c++` with unsigned 128-bit integers are sufficient. No packages, network access or earlier files are needed for the new proof. The first command verifies the new bounds, including the finite-length statement. The second runs the rational comparisons in the conditional example. To repeat the unchanged upper proof, use the [Round 4 verifier](../capacity_tightening_r4/verify_all_certificates_r4.py).

The main checker validates the exact certificate filenames and SHA-256 digests, then independently reconstructs the inequalities. `graph.bin` encodes one bit per window in base-four ACGT order, least significant bit first inside each byte. `charge.txt` and `envelope.txt` contain integer columns in the continuation-class order rebuilt by the verifier, beginning with a sink zero. All sums use widened or checked integer arithmetic. The difference of two enclosures uses opposite rounding directions. The positive left transfer uses the rounded upper input as an exact initial column so that the subtractions remain valid. The binary logarithms use rational series with remainder bounds.

The final isolated replay exited 0 in 114 seconds. The largest child RSS was 2,991,112,192 bytes on macOS, below 14 GB. The supplemental checker exited 0. Changing a single bit in each of the three certificate files separately gave exit 1 each time, including with optimized Python. These tests cover data integrity against the supplied verifier.

The LaTeX insert follows Rounds 3 and 4 and uses their equation labels. The combined document compiled with the manuscript's theorem declarations. The project copy is in `capacity_tightening_r5/`. Earlier rounds and the manuscript remain unchanged.

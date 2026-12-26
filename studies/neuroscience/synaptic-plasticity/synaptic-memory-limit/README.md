# How long can a synapse remember one input?

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#read-the-argument-or-check-the-calculations)　✦　[Credit and reuse](#credit-and-reuse)

Pomirleanu Vlad-Andrei · Research draft · 25 December 2026

[Technical report, 6 pages](paper.pdf) · [Mathematical proofs and certificates, 110 pages](supplement.pdf) · [Verification guide](proofs/README.md) · [Replay log](proofs/replay.log)

A model synapse receives a series of signals. Its measured strength can take just two values, but several internal states can give the same reading. Two synapses that look identical now can therefore react differently to the next signal.

**When does an extra state help?** At a delay of 0.64 later inputs on average, the best three-state rule remembers the chosen input just as well as a rule that copies the most recent signal. A fourth state already does better. Page 2 of the report works through the example.

At much longer delays, the paper examines a proposed limit on memory. The bound holds for up to seven states under the stated assumptions. An eight-state cycle exceeds it. These are results about a mathematical model of a synapse.

## Read the argument or check the calculations

The short report gives the example and the main results. The [supplement](supplement.pdf) contains the arguments, with source files in [sections](sections/). The [proofs folder](proofs/) contains finite checks, their input files and a recorded run.

Start in `synaptic-memory-limit/`. The first run skips two expensive checks. The second runs the complete set. Keep Python assertions enabled.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install numpy sympy
.venv/bin/python proofs/replay.py
.venv/bin/python proofs/replay.py --full
```

The short run should report `ALL 25 FINITE CHECKS PASSED`. The full run should report `ALL 27 FINITE CHECKS PASSED`.

The [recorded run](proofs/replay.log) shows the output for each finite inequality and implementation test. The analytic proofs still require independent review. Neither manuscript has been formally verified or peer reviewed.

## Rebuild the papers

The [report source](paper.tex) and [companion source](supplement.tex) use the [numbered proof sections](sections/). To rebuild both PDFs, run the following commands in this directory.

~~~sh
tectonic paper.tex
tectonic supplement.tex
~~~

The [previous manuscript](https://github.com/sparklesviii23/bio-works/blob/2adfef5f6c365f2e6bdadd4e78955dea9caeacfb/synaptic-memory-limit/paper.pdf), [original code](code/), [logs](logs/) and [figure](figure.pdf) remain available for comparison. Section 37 of the companion discusses the original paper and its supplementary assumptions.

<details>
<summary><b>Model, proof locations and the scope of the 2013 bound</b></summary>

## Model

Independent input signs drive two stochastic update matrices. The internal state has a stationary distribution before the tracked input. Subsequent events form a Poisson process with mean count $t$. The signal $S(t)$ is the covariance of the tracked sign with the observed binary weight. The envelope $\mathcal E_M(t)$ maximizes this signal over models with at most $M$ states. The maximizing model can depend on $t$.

The normalization follows equation (47) of the [2013 supplement](https://ganguli-gang.stanford.edu/pdf/Synapse.NIPS14.Supp.pdf). The bias-dependent formulas use that convention. The counterexamples have fair inputs, for which the correction in equation (46) leaves the signal unchanged.

## Results and proof locations

| Question | Result in the draft | Proof sections |
| --- | --- | --- |
| When does copying the newest input cease to be optimal? | The first crossing occurs at $0.65666116015\ldots$ for three states and $0.632065586\ldots$ for four or more. Explicit formulas cover every state count through $t=0.815$. | 1–3 |
| How can the optimum be specified at other ages? | A convergent series with an error bound and a finite implicit characterization cover all finite ages. The implicit equations can be large. | 4–5 |
| Can a brief peak exceed the order predicted near $M^2$? | At $t=M^2$ the optimal height is of order $1/M$ pointwise. No averaging or monotonicity of the curve is required. | 9–15 |
| How fast does the optimal late coefficient grow? | For $\Lambda_M=\lim_{t\to\infty}t\mathcal E_M(t)$, the ratio $\Lambda_M/M^{3/2}$ tends to $0.0574065089777849514\ldots$. The same limit holds with weight-monotone updates. | 21, 28–36 |

## Scope of the 2013 bound

The first branch of the [Lahiri–Ganguli bound](https://ganguli-gang.stanford.edu/pdf/Synapse.NIPS14.pdf) holds for every $M\ge2$. The second branch proposes $S(t)\le (M-1)/(et)$ for $t\ge M-1$. A weight-monotone update allows potentiation only to preserve or raise the weight and depression only to preserve or lower it.

| States | Unrestricted updates | Weight-monotone updates |
| --- | --- | --- |
| 2–7 | Holds | Holds |
| 8 | Fails | **Open** |
| 9 or more | Fails | Fails |

A failure means that for every sufficiently large target age some admissible model exceeds the bound. Sections 6–8 and 16–20 give the small-state bounds and the counterexamples.

For eight states with weight-monotone updates, Sections 22–27 give $1\le e\Lambda_8^{\mathrm{mon}}/7\le1.081$. The upper endpoint allows an excess of 8.1%. Whether any positive excess is attainable remains unresolved.

</details>

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

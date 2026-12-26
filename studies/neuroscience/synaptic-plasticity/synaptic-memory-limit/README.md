# Memory limits of complex synapses at early and late times

Pomirleanu Vlad-Andrei · Research draft · 25 December 2026

[Technical report, 6 pages](paper.pdf) · [Mathematical proofs and certificates, 110 pages](supplement.pdf) · [Verification guide](proofs/README.md) · [Replay log](proofs/replay.log)

A synapse can have many internal states even when its measured weight has only two values. How much can that weight reveal about one past input? The answer depends both on the number of states and on how many later inputs have arrived.

At a mean delay of $t=0.64$ events, for example, the best three-state device still does as well as a device that simply copies the last input. A fourth state already improves the signal. Page 2 of the report gives the rule and computes its advantage.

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

## Verification and sources

Run the following command from this directory with Python 3, NumPy, SymPy and assertions enabled.

~~~sh
python3 proofs/replay.py --full
~~~

The [recorded run](proofs/replay.log) passed all 27 checks. These cover finite inequalities and implementation tests. The analytic proofs still require independent review. Neither manuscript has been formally verified or peer reviewed.

The [report source](paper.tex) and [companion source](supplement.tex) use the [numbered proof sections](sections/). To rebuild both PDFs, run the following commands in this directory.

~~~sh
tectonic paper.tex
tectonic supplement.tex
~~~

The [previous manuscript](https://github.com/sparklesviii23/bio-works/blob/2adfef5f6c365f2e6bdadd4e78955dea9caeacfb/synaptic-memory-limit/paper.pdf), [original code](code/), [logs](logs/) and [figure](figure.pdf) remain available for comparison. Section 37 of the companion discusses the original paper and its supplementary assumptions.

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

# How long can a synapse remember one input?

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#read-the-argument-or-check-the-calculations)　✦　[Credit and reuse](#credit-and-reuse)

Pomirleanu Vlad-Andrei · Research report (revised) · 26 December 2026

[Technical report, 7 pages](paper.pdf) · [Mathematical proofs and certificates, 125 pages](supplement.pdf) · [Verification guide](proofs/README.md) · [Extension certificates](proofs/extensions/README.md) · [Original replay log](proofs/replay.log) · [Extension replay log](logs/extensions_replay.log)

> **Verdict at a glance — What is solved, disproved, and still open:**
>
> - **Proved:** Exact short-delay optimal rules and crossings (`0.65666116015...` for $M=3$, `0.632065586...` for $M\ge 4$ under Eq. (47); shifting strictly earlier to `0.6320141216...` under Eq. (46), `cert_eq46_early.py`); pointwise $\Theta(1/M)$ height at $t=M^2$; single-synapse multi-timescale envelope $\Theta(M/\ln(t_2/t_1))$; sharp late-time coefficient $C_* = 0.05740650897\ldots$ under both Eqs. (47) and (46) and bounded continuous weights (`cert_eq46_late_and_L2.py`); mutual information regimes ($\Theta((\ln M)/t)$ for rare biased inputs vs. $\frac12 C_*^2 M^3/t^2$ for fair inputs); the **sharp universal thermodynamic memory law** $t|S(t)| \le (C_{\mathrm{thermo}} + o(1))M\Sigma_{\mathrm{tot}}^{1/4}$ with $C_{\mathrm{thermo}} = 0.340220916555\ldots$ across all finite Markov chains (`cert_sharp_C_thermo.py`), forcing $\Sigma_{\mathrm{tot}} = \Omega(M^2)$ nats and $\mathcal A = \Omega(M^3)$ jumps to reach $M^{3/2}/t$; the 2013 Lahiri–Ganguli bound for $M \le 7$; and at $M = 8$ under weight monotonicity, **all** 6-edge multi-exit 3-visible + 5-hidden limits (`cert_3vis_m8.c`, `cert_3vis_m8_partC.c`, `5.79 × 10^9` strict outward-rounded boxes) plus general Anti-aligned ($u \le 3/7$) and Same-weight ($u \le 3/14$) endpoint classes (`verify_general_m8_theorems.py`).
> - **Disproved:** (1) The proposed 2013 late bound $S(t) \le (M-1)/(et)$ for $M \ge 8$ unrestricted (`1.00624753 × 7/e`) and $M \ge 9$ weight-monotone (`1.00958295 × 8/e`, `ring.py`); (2) any gain from bounded multi-level/continuous weights over binary $\pm 1$ weights ($\mathcal E_M^{\mathrm{cont}} = \mathcal E_M$, whereas variance-normalized $L^2(\pi)$ weights strictly beat binary by $\ge 11.64\%$ at $C_*^{L^2} = 0.06408948\ldots$); (3) sustaining $M^{3/2}/t$ across a wide window with a single fixed synapse; and (4) any purely dimension-free operator or KYP-SDP proof of the $M=8$ weight-monotone conjecture (`verify_general_m8_theorems.py`: explicit 4-state Markov chain at $u = 1/4$ obeying full Markov positivity, the endpoint polytope, and $\langle v, Aw\rangle_\pi = \langle w, Aw\rangle_\pi$ to `5.9e-31`, yet reaching `1.006000643 > 1`).
> - **Still open:** Whether $e\Lambda_8^{\mathrm{mon}} = 7$ holds for general non-singular tangled 8-state weight-monotone graphs with 4–8 simultaneously active states in the residual middle angle band (`0.095 < u < 0.70` for Aligned endpoints; `3/14 < u < 0.70` for Same-weight; `3/7 < u < 0.70` for Anti-aligned; proven ceiling $\le 1.081 \times 7$), exact intermediate-time leading constants ($1 \ll t \ll M^{7/2}$), whether $C_*^{L^2}$ is also the matching upper bound for $L^2$-normalized weights, and independent peer review / formal proof-assistant verification of the analytic reductions.

A model synapse receives a series of signals. Its measured strength can take just two values, but several internal states can give the same reading. Two synapses that look identical now can therefore react differently to the next signal.

**When does an extra state help?** At a delay of 0.64 later inputs on average, the best three-state rule remembers the chosen input just as well as a rule that copies the most recent signal. A fourth state already does better (crossing at $0.632065586\ldots$ under Eq. (47) and strictly earlier at $0.6320141216\ldots$ under the noise-corrected Eq. (46) normalization). Page 2 of the report works through the example.

**What are the long-delay, information, and energetic limits?** At long delays, the optimal memory coefficient grows as $C_* M^{3/2}$ ($C_* = 0.05740650897\ldots$) for binary or bounded continuous weights under both Eqs. (47) and (46), whereas variance-normalized $L^2(\pi)$ continuous weights strictly beat binary weights by at least $11.64\%$. Sustaining memory across a simultaneous window $[t_1, t_2]$ with a single fixed synapse collapses to $\Theta(M/\ln(t_2/t_1))$. Across **every** finite-state Markov chain with total entropy production $\Sigma_{\mathrm{tot}}$ over $[0, t]$, memory obeys the sharp universal thermodynamic law $t|S(t)| \le (C_{\mathrm{thermo}} + o(1)) M \Sigma_{\mathrm{tot}}^{1/4}$ with $C_{\mathrm{thermo}} = 0.340220916555\ldots$, and reaching $M^{3/2}/t$ requires $\Sigma_{\mathrm{tot}} = \Omega(M^2)$ nats of dissipation and $\mathcal A = \Omega(M^3)$ internal transitions.

**What happens at eight states?** The 2013 Lahiri–Ganguli late bound holds through seven states and breaks at eight unrestricted states. Under weight monotonicity, we certify all 6-edge multi-exit 3-visible + 5-hidden eight-state limits ($5.79\times 10^9$ strict IEEE-754 outward-rounded boxes) and unconditionally close two of the three general endpoint classes (anti-aligned for $u \le 3/7$, same-weight for $u \le 3/14$), and prove an exact 30-digit structural obstruction showing why no dimension-free operator or KYP-SDP relaxation can close the final remaining aligned regime on $0.095 < u < 0.70$.

## Read the argument or check the calculations

The 7-page [technical report](paper.pdf) summarizes all results. The [companion volume](supplement.pdf) contains the complete proofs (Sections 1–43), with LaTeX sources in [sections](sections/). The [proofs folder](proofs/) contains all finite checks, their input files, the [extension certificates](proofs/extensions/), and recorded replay logs.

Start in `studies/neuroscience/synaptic-plasticity/synaptic-memory-limit/`. Keep Python assertions enabled.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install numpy scipy sympy mpmath
.venv/bin/python proofs/replay.py              # 25 core pure-Python checks
.venv/bin/python proofs/replay.py --full       # 27 original checks
.venv/bin/python proofs/replay.py --extensions # 9 Python extension certificates (§§38-43)
.venv/bin/python proofs/replay.py --all        # all 36 Python checks
```

The standalone strict IEEE-754 C certificates (`proofs/extensions/cert_3vis_m8.c` and `cert_3vis_m8_partC.c`, covering Section 41 across $5.79\times 10^9$ boxes) compile with `clang -O3 -fno-fast-math -pthread ... -lm`; see [`proofs/extensions/README.md`](proofs/extensions/README.md) for exact commands.

The [original replay log](proofs/replay.log) and [extension replay log](logs/extensions_replay.log) record the complete outputs. Neither manuscript has been formally verified in a proof assistant or independently peer reviewed.

## Rebuild the papers

The [report source](paper.tex) and [companion source](supplement.tex) use the [numbered proof sections](sections/). To rebuild both PDFs, run the following commands in this directory.

~~~sh
tectonic paper.tex
tectonic supplement.tex
~~~

The [previous manuscript](https://github.com/sparklesviii23/bio-works/blob/2adfef5f6c365f2e6bdadd4e78955dea9caeacfb/synaptic-memory-limit/paper.pdf), [original code](code/), [logs](logs/) and [figure](figure.pdf) remain available for comparison. Section 37 of the companion discusses the original paper and its supplementary assumptions.

<details>
<summary><b>Model, complete results table, and scope of the 2013 bound</b></summary>

## Model

Independent input signs drive two stochastic update matrices $P, D$ with stationary law $\pi K = \pi$ ($K = fP + (1-f)D$). Subsequent events form a Poisson process with mean count $t$. The Equation (47) signal is $S(t) = \operatorname{Cov}(\xi_0, w(X_t)) = 2f(1-f)\pi(P-D)e^{t(K-I)}w$, with envelope $\mathcal E_M(t) = \sup_{\le M\text{ states}} S(t)$; Equation (46) divides by $\sqrt{1 - (2f-1)^2(\mathbb E_\pi[w])^2}$.

## Results and proof locations

| Question | Result | Proof sections |
| --- | --- | --- |
| When does copying the newest input cease to be optimal? | First crossing at $0.65666116015\ldots$ ($M=3$) and $0.632065586\ldots$ ($M\ge 4$) under Eq. (47); shifts earlier to $0.6320141216\ldots$ ($M\ge 4$), $0.6565539553\ldots$ ($M=3$ serial), and $0.6863039799\ldots$ ($M=3$ OR) under Eq. (46). | 1–5, 38 |
| Do multi-level or continuous weights help? | Bounded weights $w \in [-1,1]^M$ give no improvement ($\mathcal E_M^{\mathrm{cont}} = \mathcal E_M$, $\mathcal E_M^{\mathrm{mon,cont}} = \mathcal E_M^{\mathrm{mon}}$). Variance-normalized $L^2(\pi)$ weights strictly beat binary weights at early ($\sqrt{e^{-2t}I_0(2t)}$) and late ($\ge C_*^{L^2} M^{3/2}$, $C_*^{L^2} = 0.06408948\ldots > 1.11641\,C_*$) times, while obeying $(M-1)/(et)$ for $M \le 5$. | 38 |
| Can a brief peak exceed $1/M$ near $t=M^2$, or last across $[t_1,t_2]$? | Pointwise optimum near $t=M^2$ is $\Theta(1/M)$. A single fixed synapse sustained over $[t_1,t_2]$ collapses to $\Theta(M/\ln(t_2/t_1))$ (matched by a reversible geometric serial chain), while oscillating clocks reach unsigned area $\int_0^\infty |S(t)|\,dt = \Omega(M^{3/2})$. | 9–15, 39 |
| What is the mutual information capacity $\mathcal I_M(t) = \sup I(\xi_0; w(X_t))$? | Rare inputs achieve $\frac12\ln M - O(\ln\ln M) \le \liminf t\,\mathcal I_M(t) \le \ln M$. Fair inputs obey $\lim_{t\to\infty} t^2 \mathcal I_M^{\mathrm{fair}}(t) = \frac12(\Lambda_M^{(46)})^2 \sim \frac12 C_*^2 M^3$. | 39 |
| How fast does the unconstrained late coefficient grow? | $\Lambda_M / M^{3/2} \to C_* = \frac{8D_*}{3\sqrt3\,\pi^2} = 0.0574065089777849514\ldots$ under both Eqs. (47) and (46) and both unrestricted and weight-monotone updates. | 21, 28–36, 38 |
| What is the thermodynamic & kinetic cost of memory? | Sharp universal law $\limsup_{\Sigma_{\mathrm{tot}}\to\infty}\sup_{M\ge 2}\frac{t|S(t)|}{M\Sigma_{\mathrm{tot}}^{1/4}} = C_{\mathrm{thermo}} = 0.34022091655493979884\ldots$ across all finite Markov chains; reaching $M^{3/2}/t$ requires $\Sigma_{\mathrm{tot}} = \Omega(M^2)$ and $\mathcal A = \Omega(M^3)$. | 40 |

## Scope of the 2013 bound

The first branch of the [Lahiri–Ganguli bound](https://ganguli-gang.stanford.edu/pdf/Synapse.NIPS14.pdf) holds for every $M\ge 2$. The second branch proposes $S(t)\le (M-1)/(et)$ for $t\ge M-1$.

| States | Unrestricted updates | Weight-monotone updates |
| --- | --- | --- |
| 2–7 | Holds | Holds |
| 8 | Fails ($1.00624753 \times 7/e$) | **Partially closed / Open** for general 4–8 active states on $0.095 < u < 0.70$ |
| 9 or more | Fails | Fails ($1.00958295 \times 8/e$) |

For eight states with weight-monotone updates ($1 \le e\Lambda_8^{\mathrm{mon}}/7 \le 1.081$): Sections 22–24 close $u \le 0.095$ and $u \ge 0.70$; Section 41 certifies **all** 6-edge multi-exit 3-visible + 5-hidden limits; Section 42 proves the 5-line Universal Endpoint Potential Theorem closing general Anti-aligned graphs on $0 < u \le 3/7$ and Same-weight graphs on $0 < u \le 3/14$; and Section 43 proves via an explicit 30-digit 4-state obstruction (`1.006000643 > 1`) that no dimension-free operator or KYP-SDP relaxation can close the final aligned regime on $0.095 < u < 0.70$.

</details>

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

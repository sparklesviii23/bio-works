# Three questions in the physics of blood

[Bio Works](../../../../README.md#study-index)　✦　[Run the checks](#replaying-the-numerical-checks)　✦　[Credit and reuse](#credit-and-reuse)

**Pomirleanu Vlad-Andrei** · December 2026 · draft

[Paper](paper.pdf) · [LaTeX source](paper.tex) · [Video](video/)

**Can blood flow keep oscillating if one branch of a network carries no red cells?** In the three-node model studied here, the answer is no. If both inlet pressures stay equal and constant, and the branch stays free of red cells, the flow eventually settles.

A second model follows a local rise in clotting activity. Under the starting conditions in the paper, the activity spreads as a wave that settles into a fixed shape and speed.

The third model concerns the delay in blood cell production. Imagine that every cell takes exactly the same time to mature. In the linear model, this fixed delay is the most destabilising choice among delays with the same average.

The paper contains the mathematical arguments. The [programs](code/) draw out what the models predict, and the [logs](logs/) record the numerical checks. The draft has not been peer reviewed or formally verified.

## Video

[![Watch the video: Three questions in the physics of blood](video/poster.jpg)](https://github.com/sparklesviii23/bio-works/raw/main/studies/cardiovascular-science/hemorheology/blood-physics-open-questions/video/three-questions-in-the-physics-of-blood.mp4)

[Watch or download the video](https://github.com/sparklesviii23/bio-works/raw/main/studies/cardiovascular-science/hemorheology/blood-physics-open-questions/video/three-questions-in-the-physics-of-blood.mp4) (5 minutes, 1080p, narrated, 98 MB). It explains the three results, their limits and the questions left unsolved.

The network, clotting and delay curves are computed from the models in the paper. The two proof animations marked "schematic" are drawings, cell speeds are compressed, and the clot fibres are illustrative.

## Replaying the numerical checks

Start in `blood-physics-open-questions/` with Python 3 and a shell. The last command runs seven scripts and replaces their output in [logs](logs/).

```sh
python3 -m venv .venv
.venv/bin/python -m pip install numpy scipy sympy
PYTHON="$PWD/.venv/bin/python" sh code/run_all.sh
```

A successful run ends with `all scripts finished`. The calculations illustrate the proofs. They cannot establish them.

## Results

| Question | Source | Result |
|---|---|---|
| Can a three-node capillary network oscillate when its redundant vessel carries no red cells? | Conjectured impossible, Ben-Ami et al. 2022 (arXiv:2203.02308) | Proved impossible. Every solution that stays in this regime settles to a steady state (Theorem 1). |
| In the eight-component clotting model, do solutions that start above the stationary pulse converge to the travelling wave? | "Not proved", Ratto, Marion and Volpert 2019 (arXiv:1904.01839) | Proved for initial data below the unstable state at infinity (Theorem 7). |
| Is a single discrete delay the most destabilising delay distribution of a given mean in the linear blood-cell production equation? | Bernard, Bélair and Mackey 2001; proved by Bernard and Crauste 2015 under an exponential-moment condition | Short proof for every distribution with finite mean, including the critical mean (Theorem 14). A modest extension of the 2015 result. |

## Limits

- The conclusions apply only under the assumptions of the three mathematical models.
- The first result does not cover a redundant vessel that carries red cells without delay. That reading of the conjecture is still open.
- Convergence of front-like data (Theorem 6) is credited to earlier work. No priority is claimed for it.
- The literature search was not exhaustive. Three possibly relevant works could not be read in full: Volpert, Volpert and Volpert 1994; Roquejoffre, Terman and Volpert 1996; Kaslik and Kökövics 2023.

## Questions examined but not solved

- Is red-cell flickering thermal or actively driven?
- What sets the nucleation rate of sickle haemoglobin?
- What is the stress-free shape of the red-cell cytoskeleton?
- Why is the normal haematocrit about 40 to 45 percent?
- How do reticulocytes clog the filter of the spleen?
- Does local stability imply global stability in Mackey–Glass-type models of blood-cell production?
- How do rouleaux models behave after the gelation time?

## Credit and reuse

If you build on this work, please credit Pomirleanu Vlad-Andrei and cite the study or the specific file you used. If you are unsure how to cite it or need different terms, [please get in touch][reuse-contact].

© 2026 **Pomirleanu Vlad-Andrei** · [MIT for code and formal proofs](../../../../LICENSE) · [CC BY 4.0 for original text and figures][cc-by]

[reuse-contact]: https://github.com/sparklesviii23/bio-works/issues/new
[cc-by]: https://creativecommons.org/licenses/by/4.0/

[↑ Bio Works · Study index](../../../../README.md#study-index)

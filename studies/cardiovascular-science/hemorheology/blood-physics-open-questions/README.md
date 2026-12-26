# Three questions in the physics of blood

**Pomirleanu Vlad-Andrei** · December 2026 · draft

Paper: [`paper.pdf`](paper.pdf), source [`paper.tex`](paper.tex). The proofs are written out in full. They have not been refereed or formalised.

## Video

[![Watch the video: Three questions in the physics of blood](video/poster.jpg)](https://github.com/sparklesviii23/bio-works/raw/main/studies/cardiovascular-science/hemorheology/blood-physics-open-questions/video/three-questions-in-the-physics-of-blood.mp4)

[Watch or download the video](https://github.com/sparklesviii23/bio-works/raw/main/studies/cardiovascular-science/hemorheology/blood-physics-open-questions/video/three-questions-in-the-physics-of-blood.mp4) (5 minutes, 1080p, narrated, 98 MB). It explains the three results, their limits and the questions left unsolved.

The network, clotting and delay curves are computed from the models in the paper. The two proof animations marked "schematic" are drawings, cell speeds are compressed, and the clot fibres are illustrative.

## Results

| Question | Source | Result |
|---|---|---|
| Can a three-node capillary network oscillate when its redundant vessel carries no red cells? | Conjectured impossible, Ben-Ami et al. 2022 (arXiv:2203.02308) | Proved impossible. Every solution that stays in this regime settles to a steady state (Theorem 1). |
| In the eight-component clotting model, do solutions that start above the stationary pulse converge to the travelling wave? | "Not proved", Ratto, Marion and Volpert 2019 (arXiv:1904.01839) | Proved for initial data below the unstable state at infinity (Theorem 7). |
| Is a single discrete delay the most destabilising delay distribution of a given mean in the linear blood-cell production equation? | Bernard, Bélair and Mackey 2001; proved by Bernard and Crauste 2015 under an exponential-moment condition | Short proof for every distribution with finite mean, including the critical mean (Theorem 14). A modest extension of the 2015 result. |

## Limits

- The results concern the stated mathematical models, not blood itself.
- The first result does not cover a redundant vessel that carries red cells without delay. That reading of the conjecture is still open.
- Convergence of front-like data (Theorem 6) is credited to earlier work. No priority is claimed for it.
- The literature search was not exhaustive. Three possibly relevant works could not be read in full: Volpert, Volpert and Volpert 1994; Roquejoffre, Terman and Volpert 1996; Kaslik and Kökövics 2023.

## Replaying the numerical checks

The scripts need Python 3 with numpy, scipy and sympy.

```bash
cd code && PYTHON=python3 sh run_all.sh
```

Output goes to `logs/`. The computations are floating-point illustrations and are not used in any proof.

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

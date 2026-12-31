# Design Decisions

**Author:** Pomirleanu Vlad-Andrei  
**Scope:** Theoretical modeling and public-data reanalysis. Not medical advice or clinical dosing guidance.

1. **Joint flux-variable LP linearization (`p_{i,j}, phi_{i,j}`):** Rather than restricting the Foster–Lyapunov linear program to a single fixed feedback law $u(x_2)$, introducing auxiliary birth-flux variables $0 \le \phi_{i,j} \le U_{\max} p_{i,j}$ relaxes every stationary feedback policy simultaneously within one convex linear program. Any certified dual lower bound therefore holds across the entire bounded policy class.
2. **Poisson-domination tail truncation:** Setting `K1` high enough that the exact Poisson($U_{\max}$) survival probability stays below `3e-3` (and as low as `2.1e-7` at $N_1 = 0.5$) keeps box dimensions compact enough for direct sparse linear systems and rapid exact rational dual checks.
3. **Factorial mass-action dimer propensity:** Physical collision kinetics dictate propensity $X_1(X_1-1)$ rather than continuous $X_1^2$. At sub-unit copy numbers ($N_1 < 1$), $X_1 = 1$ produces zero physical dimers, so continuous approximations severely overestimate noise floors and distort effective turnover budgets.
4. **Zero external dependencies in HTML explorer:** Inline SVG/Canvas rendering omits all external URLs so the interactive explorer runs strictly offline.

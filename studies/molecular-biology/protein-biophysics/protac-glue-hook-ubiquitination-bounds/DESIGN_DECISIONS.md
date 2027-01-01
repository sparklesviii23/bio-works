# Modeling & Architectural Design Decisions

**Author:** Pomirleanu Vlad-Andrei

---

## 1. Exact Conservation-Free 3-Body Algebra Over `Rat` Without Square-Root Axioms

Classical treatments of the Douglass–Spiegel 3-body equilibrium (`Douglass et al., JACS 2013`) often invoke low-receptor approximations (`Pt, Et << Kp, Ke`) or numerical cubic root-finding. In [formal/ProtacHookUbiquitinationBounds.lean](formal/ProtacHookUbiquitinationBounds.lean), substituting `Pt - T = p * (Kp + d) / Kp` and `Et - T = e * (Ke + d) / Ke` directly into `T = alpha * p * e * d / (Kp * Ke)` yields the exact conservation-free identity `(Pt - T)(Et - T) * alpha * d = T * (Kp + d)(Ke + d)` (**Theorem 1**).

Parameterizing dissociation constants as squares of positive rational scales (`Kp = sP^2`, `Ke = sE^2`) permits exact square completion of the dimensionless resistance factor `phi(sP^2, sE^2, d) - (sP + sE)^2 = (sP * sE - d)^2 / d` (**Theorem 2b**) entirely over `Rat` without irrational square-root extensions, while remaining dense in `(0, infinity)`.

---

## 2. Inductive Strict Bernoulli Proof of the General-`N` Sabatier Volcano

Catalytic multi-turnover flux `vTurn(alpha, N) = (k_off / alpha) * (k_ub / (k_ub + k_off / alpha))^N` (`N = m + 2 >= 2`) involves arbitrary natural-number exponents `N`, preventing fixed-degree polynomial factoring. Introducing the dimensionless ratio `u = k_off / (alpha * k_ub)` and shifting around the candidate optimum `u* = 1 / (m + 1)` via `1 + u = (1 + u*)(1 + z)` transforms global volcano optimality into the strict rational Bernoulli inequality `(1 + z)^(m + 2) > 1 + (m + 2) * z` for `z != 0` and `1 + z > 0`. This design certifies the unique interior Sabatier optimum `alpha* = (N - 1) * k_off / k_ub` (equivalently `N_ub * k_off / k_ub` for `1` priming transition plus `N_ub` ubiquitin transfers) for **all** `N >= 2` in pure core Lean 4 (**Theorem 7a**).

---

## 3. Distinguishing Target-Covalent vs. E3-Covalent Degrader Topologies

Experimental literature reports divergent outcomes for covalent PROTACs: irreversible warheads on the target (e.g., cyanoacrylamide/acrylamide BTK PROTACs) frequently lose sub-stoichiometric catalysis and exhibit high-dose self-competition, whereas electrophilic E3 recruiters (`DCAF16` `Cys58`, `DCAF11`, `RNF114`, `FEM1B`) behave as pseudo-binary catalytic glues. **Theorem 5** and [src/module4_kinetic_and_covalent_regimes.py](src/module4_kinetic_and_covalent_regimes.py) separate these regimes explicitly:
- **Target-covalent irreversible consumption** ties one degrader molecule permanently to each degraded substrate (`DeltaP <= Dt`, `TON <= 1`), while residual free drug still saturates free E3 (`Et / (1 + d / Ke)`).
- **E3-covalent adduct formation** (`E_star`) converts the E3 ligase itself into a modified catalytic receptor that engages free target `s` via strictly monotonic 2-body Michaelis–Menten saturation `E_star * s / (K_tern + s)`, eliminating the high-dose Hook collapse and shifting the turnover ceiling to `k_cat / k_E3_burnout` (E3 resynthesis/turnover rate).

---

## 4. Separation of Static Crystal Packing From Solution Residence-Time Proofreading

Auditing `16` experimental ternary structures in [src/module3_pdb_audit.py](src/module3_pdb_audit.py) revealed an instructive biophysical subtlety: negatively cooperative `CRBN-BRD4(BD1)` crystal structures (`6BOY` `dBET6`, `alpha = 0.6`; `6BN7` `dBET23`, `alpha = 0.2`) exhibit `131` and `107` crystal-trapped heavy-atom contacts, comparable in raw count to cooperative `VHL` complexes (`5T35` `MZ1`, `112` contacts). Reporting raw contact counts alongside **neo-interface atomic efficiency** (`contacts per degrader heavy atom`: `5.73` for molecular glues/covalent-E3 vs `1.58` for bifunctional PROTACs, `3.6x`, Mann–Whitney `p = 0.0002`), **congeneric `VHL-BRD4` series ordering** (`rho = 1.000`), **canonical UniProt truncation coverage** (`median 8.1%`), and **empirical `PROTAC-DB` residence half-life correlations** (`t1/2` vs `DC50` `rho = -0.609, p = 0.0026`) prevents over-interpreting static crystal-lattice snap-shots of plastic ternary ensembles.

---

## 5. Zero-Leakage Calibration of Active Efflux & Chameleonic Transport Shifting

To test **Theorems 9 and 10** empirically in [src/module5_efflux_permeability_cellular_rescue.py](src/module5_efflux_permeability_cellular_rescue.py) without label leakage between transport assays and cellular degradation endpoints:
1. The active efflux predictor `log10(R_eff_hat)` is calibrated exclusively on the `n = 57` biophysical `Caco-2` `B2A / A2B` efflux subset (validated internally via `5`-fold CV, `rho = 0.735, p = 7.2e-11`) with zero access to cellular `DC50` or `Dmax` values.
2. When transferred onto the strictly `Caco-2`-disjoint paired biophysics cohort (`n = 257` compounds across `31` UniProt targets), the pure zero-refit Theorem 9a formula `log10(sqrt(Kp * Ke)) + log10(R_eff_hat)` is evaluated directly (`rho = 0.614, R^2 = 0.387`) alongside target-disjoint `5`-fold `GroupKFold` (`rho = 0.587`) and `1,000`-permutation null benchmarks (`p = 0.0010`), ensuring complete separation between biophysical transport calibration and cellular potency evaluation.


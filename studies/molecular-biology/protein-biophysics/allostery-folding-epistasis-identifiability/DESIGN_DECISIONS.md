# Architectural & Biophysical Design Decisions

**Author:** Pomirleanu Vlad-Andrei

**Machine-verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope note:** theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## 1. Pure Lean 4.36.0 Core Over Exact Rationals (`Rat`)

- **Decision:** Formalize Theorems 1--8 (and Bonus Theorem 9 on single-concentration occupancy factorization) in [AllosteryEpistasisIdentifiability.lean](formal/AllosteryEpistasisIdentifiability.lean) over `Rat` using zero external library imports.
- **Rationale:** Every Boltzmann equilibrium isotherm ($p_{\mathrm{fold}} = 1/(1+x)$, $p_{\mathrm{bound}} = L/(L + K_d(1+x))$), MWC apparent dissociation constant ($K_R(1+L)/(1+cL)$), double-mutant cycle ratio ($\Omega_{\mathrm{fold}}, \Omega_{\mathrm{MWC}}$), and dual-readout or two-background decoder is an exact rational map in the exponentiated free-energy variables $(x, L, K_d, c, a, b) \in \mathbb{R}_{>0}^6$. Because $\mathbb{Q}_{>0}$ is dense in $\mathbb{R}_{>0}$ and polynomial/rational identities over $\mathbb{Q}$ lift identically to any field of characteristic zero, pure Lean 4.36.0 core provides deterministic sub-second compilation without external package fragility.

## 2. Core-Anchored Two-Pass Kabsch Superposition in Structural Audits

- **Decision:** Compute both unweighted global $\mathrm{C}\alpha$ RMSD and a two-pass core-anchored Kabsch superposition fitted on the `60%` least-displaced structural core in [module3_pdb_audit.py](src/module3_pdb_audit.py).
- **Rationale:** Standard all-residue Kabsch alignment distributes large localized hinge or loop excursions (such as `ADK` LID closure or `KRAS` Switch-2 remodeling) across rigid core strands, artificially inflating apparent $\Delta\mathrm{C}\alpha$ at immobile sites. Core anchoring isolates immobile scaffolds ($0.23\text{--}0.43$ Å core RMSD across seven of eight systems) while preserving true local switch amplitude (`E63` `5.27` Å in `KRAS`, `F182` `6.12` Å in `PTP1B`, `H147/PDB His146` `3.87` Å in `Hemoglobin`). Note also that `1HHO` (oxy $R$-state) and `1A3N` (deoxy $T$-state) are paired for human hemoglobin because PDB code `2HBB` corresponds to ribosomal protein NTL9 rather than Perutz's `2HHB` deoxyhemoglobin entry.

## 3. Distinguishing Full-Titration $K_{d,\mathrm{app}}$ Coupling From Single-Concentration DMS Fitness Epistasis

- **Decision:** Pair Theorem 2 ($\Omega_{\mathrm{fold}} > 1$ universally on apparent $K_{d,\mathrm{app}}$) with Theorem 10 ($\varepsilon_{\mathrm{occ}} \propto a b z^2 - 1$ sign arch on single-concentration occupancy) when evaluating [module2_dms_allostery_deconvolution.py](src/module2_dms_allostery_deconvolution.py).
- **Rationale:** Raw single-concentration DMS fitness assays exhibit a bounded lower floor that flips additive folding destabilizations from negative synergistic cliff epistasis ($a b z^2 < 1$) to positive diminishing-returns floor epistasis ($a b z^2 > 1$). Separating this single-point floor effect from full-titration thermodynamic coupling clarifies why multi-concentration $K_{d,\mathrm{app}}$ titrations eliminate the assay floor yet still retain universally positive fake cooperative coupling ($\Omega_{\mathrm{fold}} > 1$) unless deconvolved by abundance (Theorem 7) or a stabilizing/destabilizing thermometer background (Theorem 8).

## 4. Zero-Parameter 3D Heavy-Atom Contact-Graph Laplacian Effective Conductance

- **Decision:** Model intra-protein mechanical strain propagation in [module5_contact_network_strain_allostery.py](src/module5_contact_network_strain_allostery.py) via the Moore-Penrose pseudoinverse $L^+$ of the $4.5$ Å heavy-atom contact graph Laplacian ($G_{\mathrm{eff}}(i) = |\mathcal{S}_{\mathrm{ortho}}|^{-1} \sum_{s \in \mathcal{S}_{\mathrm{ortho}}} (L^+_{ii} + L^+_{ss} - 2 L^+_{is})^{-1}$) with zero fitted parameters, benchmarked against both `200x` node-permuted and `200x` Maslov-Sneppen degree-preserving edge-rewired nulls.
- **Rationale:** Lean Theorems 10 and 11 demonstrate over `Rat` that floppy surface loops maximize local compliance $1/k_{\mathrm{local}}$ while choking transmitted strain energy $E_{\mathrm{trans}}$, whereas buried series-parallel bottleneck bridges dominate end-to-end conductance sensitivity. Testing $G_{\mathrm{eff}}$ against degree-preserving rewired networks distinguishes multi-lobe architectures (`KRAS`, where multi-hop wiring topology exceeds degree-matched random graphs across `6/6` partners) from ultra-compact single-core domains (`55--84` residues, diameter `<3` hops, where local tertiary stiffness $k_{\mathrm{tert}}$ already captures through-core conductance).

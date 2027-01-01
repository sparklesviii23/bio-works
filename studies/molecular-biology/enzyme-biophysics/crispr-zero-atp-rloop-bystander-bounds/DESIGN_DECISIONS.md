# Modeling & Architectural Design Decisions

**Author:** Pomirleanu Vlad-Andrei

**Epistemic Status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

**Scope:** Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## 1. Division-Free Homogeneous Bernoulli Derivation for Arbitrary Bystander Count `B`

- **Decision:** Theorem 6 (`(1 - u) * u^B <= B^B / (B + 1)^(B + 1)`) is formalized in pure Lean `4.36.0` core via an auxiliary division-free homogeneous Bernoulli lemma `p^m * (p + (m + 1) * d) <= (p + d)^(m + 1)` specialized at `p = (B + 1) * u` and `d = B - (B + 1) * u`.
- **Rationale:** Standard calculus proofs differentiate `(1 - u) * u^B` over real numbers, requiring real analysis libraries. The homogeneous polynomial route operates purely over ordered rational arithmetic (`Rat`) without Mathlib, handles boundary endpoints `u = 0` and `u = 1` without singular division case splits, and extends directly to arbitrary `B : Nat`.

## 2. Explicit Separation of Local Forward-Barrier vs. Shared-Tail Epistasis (Theorems 5A & 5B)

- **Decision:** Rather than assuming a single sign for dual-mismatch cleavage epistasis, [CrisprZeroAtpBounds.lean](formal/CrisprZeroAtpBounds.lean) formalizes both the additive local-barrier regime (`dual_mismatch_local_submultiplicative`, where $S_{12} < S_1 S_2$) and the compounded shared-tail regime (`dual_mismatch_tail_epistasis`, where $S_1 S_2 < S_{12} < \lambda_1 \lambda_2$).
- **Rationale:** In `WT SpCas9`, single PAM-distal mismatches (`bp 17-20`) are masked by fast terminal catalysis ($R_{\mathrm{term}} \ll 1 + R_{\mathrm{pre}}$), so two distal mismatches cooperatively cross the checkpoint threshold (`85.2%` super-multiplicative in NucleaSeq). Once engineered high-fidelity mutations (`SpCas9-HF1`, `HypaCas9`, `eSpCas9(1.1)`) amplify $R_{\mathrm{term}} \to c R_{\mathrm{term}}$, single mismatches are already unmasked and dual mismatches shift predominantly into the sub-multiplicative regime (`68.9%-70.7%` overall, `77.8%` distal$\times$distal in `SpCas9-HF1`). Formalizing both regimes captures this exact physical sign reversal.

## 3. Coupling Efficiency CSVs and Allele-Frequency PKLs in BE-Hive

- **Decision:** In [src/module4_base_editor_bystanders.py](src/module4_base_editor_bystanders.py), single-molecule allele frequencies from Figshare archive `10678097` (which normalize conditional on at least one edit within the read) are joined by unique target identifier with read-count-weighted bulk editing fractions $F_{\mathrm{edit}}$ from Figshare archive `10673816`.
- **Rationale:** Conditional frequencies among edited reads alone overestimate absolute pure yield when total editing efficiency is low ($u \to 1$, where conditional purity approaches $1/(B+1)$ rather than $(1-u)u^B \to 0$). Multiplying $F_{\mathrm{edit}}$ by conditional single-edit allele share reconstructs true per-read population yield $Y_{\mathrm{pure}} \in [0, 1]$, permitting a direct test of $(1 - u)u^B \le B^B/(B+1)^{B+1}$.

## 4. Strict Offline Isolation of Interactive Explorer

- **Decision:** [src/build_explorer.py](src/build_explorer.py) strips all external URL strings from embedded JSON metadata and renders charts with inline SVG and vanilla JavaScript.
- **Rationale:** Guarantees `100%` offline reproducibility without external CDNs, tracking scripts, or network dependencies, verified automatically by [audit/independent_verify.py](audit/independent_verify.py).

## 5. Formal Separation of Passive Nucleosome Breathing vs. Active ATP Chromatin Eviction (Theorems 9 & 10)

- **Decision:** [CrisprZeroAtpBounds.lean](formal/CrisprZeroAtpBounds.lean) formalizes post-deamination cellular repair partitioning (`nickase_ugi_repair_partition` vs. `selective_excision_bystander_shift`) and contrasts passive equilibrium nucleosome breathing (`passive_nucleosome_breathing_zero_atp_bound`, $\Delta\mu_{\mathrm{ATP}} = 0$) against an irreversible ATP-driven chromatin/helicase eviction branch (`atp_chromatin_remodeler_breaks_zero_atp_ceiling`, $\Delta\mu_{\mathrm{ATP}} > 0$).
- **Rationale:** Resolves two central cellular boundary conditions explicitly: (a) neither strand-level nickase/`MMR` bias nor symmetric per-site `UNG` reversion can cross $B^B/(B+1)^{B+1}$, whereas selective bystander excision ($q_b < q_t$) shifts the effective hazard ratio $\rho_{\mathrm{eff}} < \rho_{\mathrm{raw}}$; and (b) passive nucleosomal wrapping ($K_{\mathrm{unwrap}} \ll 1$) elevates specificity solely by sliding along the single-stage zero-ATP Pareto curve below $\lambda$, whereas ATP-coupled eviction resets intermediate R-loops irreversibly to achieve up to $\lambda^2$ quadratic discrimination.


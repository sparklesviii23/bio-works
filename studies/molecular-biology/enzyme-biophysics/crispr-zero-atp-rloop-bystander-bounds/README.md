# Zero-ATP CRISPR R-Loop Zipping Proofreading, Speed-Specificity Ceiling & Base-Editor Bystander Purity Bounds

**Author:** Pomirleanu Vlad-Andrei

> **Epistemic Status:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.
>
> **Scope:** Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance.

---

## Overview

RNA-guided CRISPR nucleases (`SpCas9`, `AsCas12a`) and CRISPR-tethered deaminase base editors (`ABE`, `BE4`, `evoAPOBEC1-BE4`, `eA3A-BE4`) interrogate and modify genomic DNA without hydrolyzing ATP or GTP (`Delta mu_ATP = 0`). Unlike ATP-driven kinetic proofreading cascades in translation or helicase remodeling, zero-ATP R-loop zipping relies entirely on reversible one-dimensional strand displacement coupled to conformational gating of the catalytic HNH nuclease domain, while base editors expose a multi-nucleotide single-stranded DNA (`ssDNA`) bubble to irreversible deamination.

This repository formalizes ten exact rational and finite-distribution theorems in pure Lean 4 (`v4.36.0`, zero Mathlib dependencies), verifies twelve continuous and stochastic differential/integral identities in SymPy (`6,000` Monte Carlo draws), and tests each mathematical prediction against five independent public experimental datasets:

1. **`29,964` High-Throughput Cleavage & Binding Kinetics Targets (`[OBSERVED DATA]`, Finkelstein Lab CHAMP + NucleaSeq, Jones et al., *Nature Biotechnology* 2021):** Simultaneous `dCas9` binding affinity shifts (`Delta ABA`) and active cleavage rate constants (`log10 k_clv`) across `WT SpCas9`, `eSpCas9(1.1)`, `HypaCas9`, `SpCas9-HF1`, and `WT AsCas12a`, including `13,680` matched double-mismatch epistasis comparisons.
2. **`16` Experimental RCSB PDB 3D Structures & `3` Canonical UniProt References (`[OBSERVED DATA]`, `Q99ZW2`, `U2UMQ6`, `P0AG76`):** Atomic-coordinate audit of HNH `His840` docking distances, `REC3` distal duplex sensing contacts, catalytic inactivation traps (`D10A`, `H840A`), and the `6VPC` `ABE8e` `TadA-8e` `5-nt` `ssDNA` editing pocket.
3. **`30,776` Single-Molecule Base-Editor Deep-Sequencing Outcome Distributions from `57,077` Library Rows (`[OBSERVED DATA]`, Arbab et al., *Cell* 2020 BE-Hive):** Matched editing efficiency and single-molecule allele frequency tables across `ABE`, `BE4`, `evoAPOBEC1-BE4`, and narrow-window `eA3A-BE4` in human `HEK293T` and `U2OS` cells, plus `4,730` matched causal `+/- UGI` (`eA3A` with vs. without uracil glycosylase inhibitor) targets quantifying cellular `UNG`/`BER` transversion partitioning.
4. **Time-Resolved Nucleosome Breathing & Active `SNF2h (+ATP)` Chromatin Remodeler Kinetics (`[OBSERVED DATA]`, Isaac et al., *eLife* 2016) + `18,363` In Vivo Human Chromosomal `MNase-seq` Targets (`[OBSERVED DATA]`, Horlbeck et al., *eLife* 2016):** Direct kinetic comparison of naked DNA, `5S` breathing nucleosomes, `601` nucleosome rotational/dyad barriers, `SNF2h + ATP` active remodeling rescue, and genome-wide human chromatin suppression.

---

## Summary of Machine-Verified Theorems (`formal/CrisprZeroAtpBounds.lean`)

All theorems in [CrisprZeroAtpBounds.lean](formal/CrisprZeroAtpBounds.lean) compile directly under Lean `4.36.0` core (`formal/lean-toolchain` = `leanprover/lean4:v4.36.0`) with zero external libraries, zero warnings, and zero incomplete proof tokens.

| Theorem | Lean 4 Identifier | Mathematical Result | Empirical Verification |
| :--- | :--- | :--- | :--- |
| **Theorem 1** | `rloop_splitting_harmonic` | Exact 1D birth-death harmonic splitting probability $h(m) = (1 + P_m)/(1 + R_M)$ satisfies PAM generator balance $(k_{\mathrm{off}} + f_0)h(0) = f_0 h(1)$, interior balance $(b_m + f_m)h(m) = b_m h(m-1) + f_m h(m+1)$, and $h(0) = 1/(1 + R_M)$. | SymPy `T1` (`residual = 0`, max numerical error $4.26 \times 10^{-14}$ across 500 random chains). |
| **Theorem 2** | `zero_atp_speed_specificity_ceiling` | Under zero-ATP detailed balance ($R_{\mathrm{on}} \le R_{\mathrm{off}} \le \lambda R_{\mathrm{on}}$, $\lambda > 1$), cleavage specificity obeys $1 \le S \le 1 + (\lambda - 1)(1 - p_{\mathrm{clv}}(R_{\mathrm{on}})) < \lambda$, equivalently $(S - 1)/(\lambda - 1) + p_{\mathrm{clv}}(R_{\mathrm{on}}) \le 1$. | SymPy `T2` (`500/500` draws) & NucleaSeq WT-vs-HiFi Pareto shift. |
| **Theorem 3** | `positional_specificity_decomposition`, `tailWeight_antitone` | Positional specificity factors into $(1 - p_{\mathrm{clv}}(R_{\mathrm{on}}))[(\lambda_\theta - 1)w_{s-1} + (\lambda - 1)\sum_{j=s}^M w_j]$ with monotonically decreasing downstream tail weight ($s_1 \le s_2 \implies T(s_2) \le T(s_1)$). | `WT SpCas9` seed (`bp 1-8`) geometric mean $S = 14.94\times$ vs masked PAM-distal (`bp 17-20`) $S = 1.033\times$ ($\rho = -0.488$, $p = 1.56 \times 10^{-8}$). |
| **Theorem 4** | `hnh_checkpoint_unmasking_tradeoff` | Scaling terminal HNH checkpoint resistance $R_{\mathrm{term}} \to c R_{\mathrm{term}}$ ($c > 1$) strictly increases distal specificity $S(1) < S(c)$ while strictly lowering on-target commitment $p_{\mathrm{clv}}(c) < p_{\mathrm{clv}}(1)$ along invariant slope $-(1 + R_{\mathrm{pre}})(\lambda - 1)$. | `eSpCas9(1.1)` unmasks distal `bp 17-20` specificity `8.92-fold` ($9.22\times$ vs $1.03\times$) at `0.633x` on-target speed; `HypaCas9` `4.67-fold` at `0.855x` speed; `SpCas9-HF1` `5.69-fold` at `0.977x` speed. |
| **Theorem 5** | `dual_mismatch_local_submultiplicative`, `dual_mismatch_tail_epistasis` | Local step-barrier increments yield strict sub-multiplicativity $S_1 S_2 - S_{12} = \Delta R_1 \Delta R_2 / (1 + R_{\mathrm{on}})^2 > 0$, whereas two masked mismatches sharing a downstream tail interact cooperatively ($S_1 S_2 < S_{12} < \lambda_1 \lambda_2$). | Predicts the observed NucleaSeq epistasis sign flip: `WT SpCas9` distal$\times$distal pairs are `85.2%` cooperative ($p = 3.14 \times 10^{-14}$), whereas checkpoint-unmasked `SpCas9-HF1` flips to `77.8%` sub-multiplicative ($p = 0.00143$, overall `70.7%` sub-multiplicative). |
| **Theorem 6** | `bystander_purity_ceiling_poly`, `bystander_purity_ceiling`, `bystander_purity_attained` | For any active-window bystander count $B \in \mathbb{N}$ and target survival $u \in [0, 1]$, single-edit purity satisfies $(1 - u)u^B \le B^B / (B + 1)^{B + 1}$ (`1/4` at $B=1$, `4/27` at $B=2$, `27/256` at $B=3$), attained at $u^* = B/(B+1)$. | Across `12,259` BE-Hive loci with comparable bystander hazard ($\rho \ge 0.85 B$), `100.0%` satisfy the equal-rate ceiling; across all `19,471` $B \ge 1$ loci, `99.94%` satisfy the rate-weighted ceiling $C(\rho)$. |
| **Theorem 7** | `pulsing_heterogeneity_invariance` | Over every normalized finite distribution `FinDist N` of cellular exposure states $u_i \in [0, 1]$, population-averaged pure yield obeys $\mathbb{E}[(1 - u)u^B] \le B^B / (B + 1)^{B + 1}$; stochastic single-visit R-loop dwell smearing tightens this to $1/(\sqrt{B+1}+\sqrt{B})^2$ (`17.16%` at $B=1$). | Cross-cell-type compliance holds identically across `HEK293T` (`99.91%-100.0%`) and `U2OS` (`99.36%-100.0%`) despite up to `2.4-fold` shifts in bulk editing efficiency. |
| **Theorem 8** | `narrow_window_ceiling_strict_gain` | Reducing active-window bystander load ($B_2 < B_1$, or continuous hazard ratio $d\ln C(\rho)/d\rho = \ln(\rho/(1+\rho)) < 0$) strictly increases maximum achievable single-edit purity. | On `684` matched active `HEK293T` $B \ge 1$ loci, narrow-window `eA3A-BE4` lowers median $\rho$ (`0.710` vs `1.184` in `BE4` and `1.787` in `evoAPOBEC1`) and raises mean $Y_{\mathrm{pure}}$ (`0.0703` vs `0.0423`, $p = 9.93 \times 10^{-39}$; vs `0.0113`, $p = 1.55 \times 10^{-92}$). |
| **Theorem 9** | `nickase_ugi_repair_partition`, `selective_excision_bystander_shift` | Symmetric nickase/`UGI` strand resolution ($p_{\mathrm{rep}} \in [0,1]$) or symmetric independent `UNG` reversion ($q \in [0,1]$) preserves $\le B^B/(B+1)^{B+1}$, whereas selective bystander excision ($q_b < q_t$) exceeds the symmetric `1/4` bound by $(q_t - q_b)/(4 q_t) > 0$. | Across `4,730` matched `HEK293T` `eA3A` `+/- UGI` targets, removing `UGI` elevates `UNG` `C->G/A` transversions `5.32-fold` (`11.83% -> 62.92%`), cutting overall pure `C->T` yield (`34.68% -> 17.40%`, $p = 2.12 \times 10^{-294}$) while enriching normalized single-edit purity among surviving `C->T` reads (`27.23% -> 35.37%`, $p = 6.19 \times 10^{-65}$). |
| **Theorem 10** | `atp_chromatin_remodeler_breaks_zero_atp_ceiling`, `passive_nucleosome_breathing_zero_atp_bound` | Passive nucleosome breathing ($K_{\mathrm{unwrap}} \in (0,1)$, $\Delta\mu_{\mathrm{ATP}}=0$) trades speed for specificity strictly below $\lambda$, whereas an irreversible ATP-driven chromatin eviction branch ($r_{\mathrm{ev}} > 0$, $\Delta\mu_{\mathrm{ATP}}>0$) breaks the zero-ATP ceiling toward $\lambda^2$. | `601` nucleosome dyad burial (`RNA#3`) slows `SpCas9` `190.7-fold` ($K_{\mathrm{unwrap}} = 0.0052$); active `SNF2h + ATP` remodeling accelerates nucleosomal cleavage `3.75-fold` (`60 min` yield `3.94% -> 35.42%`); across `18,363` human in vivo targets, `MNase` occupancy suppresses activity ($\rho_{\mathrm{partial}} = -0.159$, $p = 8.09 \times 10^{-105}$). |

---

## Key Empirical & Structural Findings

- **Atomic HNH Conformational Checkpoint & WT Distal-Mismatch Bypass (`16` PDB Structures):** Across `15` `SpCas9` structures aligned against canonical UniProt `Q99ZW2` plus `AsCas12a` (`5B43`, `U2UMQ6`), catalytically docked states (`6O0Y`, `5Y36`, `7Z4J`, `7S4X`) exhibit a mean `His840`/`Ala840` $C_\alpha$-to-DNA phosphate distance of `6.50 A` (`range 5.06-9.45 A`), cleanly separated from undocked and checkpoint-arrested complexes (`mean 18.83 A`, `range 13.19-30.06 A`, displacement `+12.33 A`, Mann-Whitney $p = 0.00140$). Notably, `7S4X` captures `WT SpCas9` docked at `5.27 A` despite a `bp 18-20` PAM-distal triple mismatch, providing a direct 3D structural mechanism for Theorem 3 distal masking.
- **Physical Origin of the Multi-Site Bystander Wall in `ABE8e` (`6VPC`):** In the `3.20 A` cryo-EM structure `6VPC` (`SpCas9 D10A` + evolved `TadA-8e` dimer), `HNH` remains undocked at `30.06 A` while chains `E` and `F` of `TadA-8e` enclose `5` displaced non-target `ssDNA` phosphates within `10.0 A` (`minimum 4.49 A`, catalytic `Zn2+` at `10.47 A`), matching the canonical `positions 4-8` five-nucleotide active deamination window.
- **Assumption-Boundary & Permutation Controls:** Testing the naive unweighted equal-rate bound ($r = 1$ using raw window substrate counts $B_{\mathrm{window}}$) across all `19,471` $B \ge 1$ BE-Hive loci identifies `1.61%` apparent exceedances concentrated in motif-selective `eA3A-BE4` (`TCR` preference where focal target rate exceeds non-cognate bystander rate, $r > 1$). Accounting for measured per-site relative hazard $\rho = B_{\mathrm{eff}}/r$ reduces exceedances `26-fold` to `0.062%` (sequencing-noise tail), while a `1,000`-shuffle permutation test confirms the negative bystander-purity scaling ($\rho_{\mathrm{Spearman}} = -0.599$ vs null $-0.0003 \pm 0.0120$, $p = 0.000999$).

---

## Repository Structure

- [formal/CrisprZeroAtpBounds.lean](formal/CrisprZeroAtpBounds.lean) & [formal/lean-toolchain](formal/lean-toolchain) — Pure Lean `4.36.0` machine-checked formalization of Theorems 1-10.
- [src/module1_symbolic_theorems.py](src/module1_symbolic_theorems.py) — SymPy symbolic residual & `6,000`-draw Monte Carlo verification of 12 continuous identities ([results/module1_symbolic_theorems.json](results/module1_symbolic_theorems.json)).
- [src/module2_crispr_rloop_kinetics.py](src/module2_crispr_rloop_kinetics.py) — `29,964`-variant NucleaSeq R-loop binding, cleavage, HiFi trade-off, and `13,680`-pair epistasis analysis ([results/module2_crispr_rloop_kinetics.json](results/module2_crispr_rloop_kinetics.json)).
- [src/module3_pdb_audit.py](src/module3_pdb_audit.py) — `16`-structure RCSB PDB mmCIF & UniProt coordinate/hygiene audit ([results/module3_pdb_audit.json](results/module3_pdb_audit.json)).
- [src/module4_base_editor_bystanders.py](src/module4_base_editor_bystanders.py) — `30,776`-outcome BE-Hive single-molecule bystander purity & narrow-window analysis ([results/module4_base_editor_bystanders.json](results/module4_base_editor_bystanders.json)).
- [src/module5_repair_and_chromatin_rescue.py](src/module5_repair_and_chromatin_rescue.py) — Cellular `BER`/`UNG` `+/- UGI` repair partitioning (`4,730` matched targets), nucleosome breathing & `SNF2h + ATP` remodeling kinetics, and `18,363` in vivo human `MNase-seq` CRISPR targets ([results/module5_repair_and_chromatin_rescue.json](results/module5_repair_and_chromatin_rescue.json)).
- [src/generate_figures.py](src/generate_figures.py) — Multi-panel figure generator producing `F1` through `F6` in `.pdf`, `.svg`, and `.png` under `figures/`.
- [src/build_explorer.py](src/build_explorer.py) & [interactive/explorer.html](interactive/explorer.html) — Self-contained `100%` offline interactive calculator and dataset explorer.
- [paper/crispr_zero_atp_rloop_bystander_bounds.tex](paper/crispr_zero_atp_rloop_bystander_bounds.tex) & [paper/crispr_zero_atp_rloop_bystander_bounds.pdf](paper/crispr_zero_atp_rloop_bystander_bounds.pdf) — Full LaTeX manuscript and compiled PDF.
- [PROTOCOL.md](PROTOCOL.md) & [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) — Pre-specified analytical protocol, data provenance, and modeling choices.
- [tests/test_study.py](tests/test_study.py) & [audit/independent_verify.py](audit/independent_verify.py) — Automated `pytest` verification suite and epistemic/technical audit gate.
- [run.sh](run.sh) — End-to-end reproducible execution script.

---

## End-to-End Reproduction

Run the complete pipeline (Lean 4 formal verification, SymPy symbolic checks, live cached public dataset reanalysis, PDB structural audit, figure generation, LaTeX PDF compilation, offline HTML generation, `pytest`, and independent audit gate):

```bash
bash run.sh
```
